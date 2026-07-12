import {
  BadRequestException,
  Injectable,
  Logger,
  NotFoundException,
  OnModuleDestroy,
  OnModuleInit,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { ConfigService } from '@nestjs/config';
import { Repository } from 'typeorm';
import Redis from 'ioredis';
import {
  MatchingQueue,
  MatchRoom,
  VoiceRoom,
  RecentMatch,
  Block,
} from '../../database/entities';
import { overlapCount } from '../../common/utils/text.util';
import { VoiceService } from '../voice/voice.service';
import { UsersService } from '../users/users.service';
import { StartMatchDto } from './dto/start-match.dto';
import { EventEmitter } from 'events';

export type MatchStatusEvent = {
  userId: string;
  status: 'queued' | 'searching' | 'matched' | 'joined' | 'left' | 'cancelled';
  queueId?: string;
  waitingCount?: number;
  estimatedSeconds?: number;
  matchRoomId?: string;
  voiceRoomId?: string;
  livekitRoomName?: string;
  livekitToken?: string;
  livekitUrl?: string;
  participants?: { id: string; nickname: string | null }[];
  partnerId?: string;
};

@Injectable()
export class MatchingService
  extends EventEmitter
  implements OnModuleInit, OnModuleDestroy
{
  private readonly logger = new Logger(MatchingService.name);
  private redis: Redis;
  private timer: NodeJS.Timeout | null = null;
  private readonly QUEUE_KEY_PREFIX = 'match:queue:';

  constructor(
    @InjectRepository(MatchingQueue)
    private readonly queueRepo: Repository<MatchingQueue>,
    @InjectRepository(MatchRoom)
    private readonly rooms: Repository<MatchRoom>,
    @InjectRepository(VoiceRoom)
    private readonly voiceRooms: Repository<VoiceRoom>,
    @InjectRepository(RecentMatch)
    private readonly recentMatches: Repository<RecentMatch>,
    @InjectRepository(Block)
    private readonly blocks: Repository<Block>,
    private readonly voiceService: VoiceService,
    private readonly usersService: UsersService,
    private readonly config: ConfigService,
  ) {
    super();
    this.setMaxListeners(100);
  }

  onModuleInit() {
    this.redis = new Redis({
      host: this.config.get('REDIS_HOST', 'localhost'),
      port: Number(this.config.get('REDIS_PORT', 6379)),
      maxRetriesPerRequest: 1,
      lazyConnect: true,
      enableOfflineQueue: false,
      retryStrategy: () => null,
    });
    this.redis.connect().catch((err) => {
      this.logger.warn(
        `Redis connect failed (matching still works via DB): ${err.message}`,
      );
    });
    this.redis.on('error', () => undefined);
    this.timer = setInterval(() => this.tick().catch(() => undefined), 1500);
  }

  onModuleDestroy() {
    if (this.timer) clearInterval(this.timer);
    try {
      void this.redis?.quit();
    } catch {
      /* ignore */
    }
  }

  private queueKey(gameId: string) {
    return `${this.QUEUE_KEY_PREFIX}${gameId}`;
  }

  async start(userId: string, dto: StartMatchDto) {
    await this.cancel(userId, false);

    const entry = await this.queueRepo.save(
      this.queueRepo.create({
        userId,
        gameId: dto.gameId,
        playStyles: dto.playStyles,
        status: 'queued',
      }),
    );

    try {
      await this.redis.zadd(this.queueKey(dto.gameId), Date.now(), entry.id);
    } catch {
      /* DB fallback */
    }

    this.emitStatus({
      userId,
      status: 'queued',
      queueId: entry.id,
      waitingCount: await this.waitingCount(dto.gameId),
      estimatedSeconds: 10,
    });

    // immediate attempt
    await this.tryMatch(entry.id);

    return {
      queueId: entry.id,
      status: 'queued' as const,
      waitingCount: await this.waitingCount(dto.gameId),
      estimatedSeconds: 10,
    };
  }

  async cancel(userId: string, emit = true) {
    const active = await this.queueRepo.find({
      where: [
        { userId, status: 'queued' },
        { userId, status: 'searching' },
      ],
    });
    for (const q of active) {
      q.status = 'cancelled';
      await this.queueRepo.save(q);
      try {
        await this.redis.zrem(this.queueKey(q.gameId), q.id);
      } catch {
        /* ignore */
      }
    }
    if (emit && active.length) {
      this.emitStatus({ userId, status: 'cancelled' });
    }
  }

  async getStatus(userId: string) {
    const q = await this.queueRepo.findOne({
      where: [
        { userId, status: 'queued' },
        { userId, status: 'searching' },
        { userId, status: 'matched' },
      ],
      order: { createdAt: 'DESC' },
    });
    if (!q) return { status: 'idle' };
    return {
      status: q.status,
      queueId: q.id,
      matchRoomId: q.matchRoomId,
      waitingCount: await this.waitingCount(q.gameId),
      estimatedSeconds: 10,
    };
  }

  async waitingCount(gameId: string) {
    try {
      return await this.redis.zcard(this.queueKey(gameId));
    } catch {
      return this.queueRepo.count({
        where: [
          { gameId, status: 'queued' },
          { gameId, status: 'searching' },
        ],
      });
    }
  }

  private async tick() {
    const pending = await this.queueRepo.find({
      where: [{ status: 'queued' }, { status: 'searching' }],
      order: { createdAt: 'ASC' },
      take: 50,
    });
    for (const q of pending) {
      q.status = 'searching';
      await this.queueRepo.save(q);
      this.emitStatus({
        userId: q.userId,
        status: 'searching',
        queueId: q.id,
        waitingCount: await this.waitingCount(q.gameId),
        estimatedSeconds: 8,
      });
      await this.tryMatch(q.id);
    }
  }

  /** Core MVP matching: same game → style overlap → FIFO; relax after timeout */
  async tryMatch(queueId: string): Promise<MatchRoom | null> {
    const self = await this.queueRepo.findOne({ where: { id: queueId } });
    if (!self || !['queued', 'searching'].includes(self.status)) return null;

    const candidates = await this.queueRepo.find({
      where: [
        { gameId: self.gameId, status: 'queued' },
        { gameId: self.gameId, status: 'searching' },
      ],
      order: { createdAt: 'ASC' },
    });

    const others = candidates.filter((c) => c.id !== self.id && c.userId !== self.userId);
    if (!others.length) return null;

    const blockedIds = await this.getBlockedPairIds(self.userId);
    const filtered: MatchingQueue[] = [];
    for (const c of others) {
      if (blockedIds.has(c.userId)) continue;
      if (await this.isBlocked(c.userId, self.userId)) continue;
      filtered.push(c);
    }
    if (!filtered.length) return null;

    const relaxMs = Number(this.config.get('MATCH_RELAX_AFTER_MS', 15000));
    const age = Date.now() - new Date(self.createdAt).getTime();
    const requireOverlap = age < relaxMs;

    let best: MatchingQueue | null = null;
    let bestScore = -1;
    for (const c of filtered) {
      const score = overlapCount(self.playStyles, c.playStyles);
      if (requireOverlap && score < 1) continue;
      if (score > bestScore) {
        bestScore = score;
        best = c;
      }
    }
    // FIFO among equal score: already ordered by createdAt, prefer earliest when score ties
    if (requireOverlap && !best) return null;
    if (!best) best = filtered[0];

    return this.createMatch(self, best);
  }

  private async getBlockedPairIds(userId: string): Promise<Set<string>> {
    const rows = await this.blocks.find({ where: { blockerId: userId } });
    return new Set(rows.map((r) => r.blockedId));
  }

  private async isBlocked(blockerId: string, blockedId: string) {
    const row = await this.blocks.findOne({ where: { blockerId, blockedId } });
    return !!row;
  }

  private async createMatch(a: MatchingQueue, b: MatchingQueue) {
    const room = await this.rooms.save(
      this.rooms.create({
        gameId: a.gameId,
        participantIds: [a.userId, b.userId],
        playStyles: Array.from(new Set([...a.playStyles, ...b.playStyles])),
        capacity: 2,
        status: 'active',
      }),
    );

    const livekitRoomName = `room_${room.id}`;
    const voice = await this.voiceRooms.save(
      this.voiceRooms.create({
        matchRoomId: room.id,
        livekitRoomName,
        status: 'open',
      }),
    );

    for (const q of [a, b]) {
      q.status = 'matched';
      q.matchRoomId = room.id;
      q.matchedAt = new Date();
      await this.queueRepo.save(q);
      try {
        await this.redis.zrem(this.queueKey(q.gameId), q.id);
      } catch {
        /* ignore */
      }
    }

    const users = await this.usersService.findByIds([a.userId, b.userId]);
    const nick = (id: string) => users.find((u) => u.id === id)?.nickname ?? null;

    for (const userId of [a.userId, b.userId]) {
      const token = await this.voiceService.createToken(
        livekitRoomName,
        userId,
        nick(userId) || userId.slice(0, 8),
      );
      const partnerId = userId === a.userId ? b.userId : a.userId;
      await this.recentMatches.save(
        this.recentMatches.create({
          userId,
          gameId: a.gameId,
          matchRoomId: room.id,
          partnerId,
        }),
      );
      this.emitStatus({
        userId,
        status: 'matched',
        matchRoomId: room.id,
        voiceRoomId: voice.id,
        livekitRoomName,
        livekitToken: token,
        livekitUrl: this.voiceService.getUrl(),
        partnerId,
        participants: [
          { id: a.userId, nickname: nick(a.userId) },
          { id: b.userId, nickname: nick(b.userId) },
        ],
      });
    }

    this.logger.log(`Matched room ${room.id}: ${a.userId} ↔ ${b.userId}`);
    return room;
  }

  emitStatus(event: MatchStatusEvent) {
    this.emit('status', event);
  }

  async leaveRoom(userId: string, matchRoomId: string) {
    const room = await this.rooms.findOne({ where: { id: matchRoomId } });
    if (!room) throw new NotFoundException('Room not found');
    if (!room.participantIds.includes(userId)) {
      throw new BadRequestException('Not a participant');
    }
    room.status = 'ended';
    room.endedAt = new Date();
    await this.rooms.save(room);

    const voice = await this.voiceRooms.findOne({ where: { matchRoomId } });
    if (voice) {
      voice.status = 'closed';
      voice.closedAt = new Date();
      await this.voiceRooms.save(voice);
    }

    for (const pid of room.participantIds) {
      this.emitStatus({
        userId: pid,
        status: 'left',
        matchRoomId,
      });
    }
    return { ok: true };
  }

  async getRoom(matchRoomId: string) {
    const room = await this.rooms.findOne({ where: { id: matchRoomId } });
    if (!room) throw new NotFoundException();
    const voice = await this.voiceRooms.findOne({ where: { matchRoomId } });
    const users = await this.usersService.findByIds(room.participantIds);
    return {
      ...room,
      voiceRoom: voice,
      participants: users.map((u) => ({
        id: u.id,
        nickname: u.nickname,
      })),
    };
  }

  /** Exposed for unit tests */
  scoreOverlap(a: string[], b: string[]) {
    return overlapCount(a, b);
  }

  pickBestCandidate(
    selfStyles: string[],
    candidates: { id: string; playStyles: string[] }[],
    requireOverlap: boolean,
  ) {
    let best: { id: string; playStyles: string[] } | null = null;
    let bestScore = -1;
    for (const c of candidates) {
      const score = overlapCount(selfStyles, c.playStyles);
      if (requireOverlap && score < 1) continue;
      if (score > bestScore) {
        bestScore = score;
        best = c;
      }
    }
    return best;
  }
}
