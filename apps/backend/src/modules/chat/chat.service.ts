import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { ConfigService } from '@nestjs/config';
import { In, Repository } from 'typeorm';
import { ChatMessage, MatchRoom, Block } from '../../database/entities';
import { filterProfanity } from '../../common/utils/text.util';
import { UsersService } from '../users/users.service';

@Injectable()
export class ChatService {
  constructor(
    @InjectRepository(ChatMessage)
    private readonly messages: Repository<ChatMessage>,
    @InjectRepository(MatchRoom)
    private readonly rooms: Repository<MatchRoom>,
    @InjectRepository(Block)
    private readonly blocks: Repository<Block>,
    private readonly usersService: UsersService,
    private readonly config: ConfigService,
  ) {}

  async assertParticipant(matchRoomId: string, userId: string) {
    const room = await this.rooms.findOne({ where: { id: matchRoomId } });
    if (!room) throw new NotFoundException('Room not found');
    if (room.status !== 'active') {
      throw new ForbiddenException('Room ended');
    }
    if (!room.participantIds.includes(userId)) {
      throw new ForbiddenException('Not a participant');
    }
    return room;
  }

  async getHistory(matchRoomId: string, userId: string) {
    await this.assertParticipant(matchRoomId, userId);
    const limit = Number(this.config.get('CHAT_HISTORY_LIMIT', 100));
    const rows = await this.messages.find({
      where: { matchRoomId },
      order: { createdAt: 'DESC' },
      take: limit,
    });

    const blocked = await this.blocks.find({ where: { blockerId: userId } });
    const blockedIds = new Set(blocked.map((b) => b.blockedId));

    return rows
      .reverse()
      .filter((m) => !m.senderId || !blockedIds.has(m.senderId))
      .map((m) => this.toDto(m));
  }

  async send(params: {
    matchRoomId: string;
    senderId: string;
    content: string;
  }) {
    const room = await this.assertParticipant(
      params.matchRoomId,
      params.senderId,
    );
    const maxLen = Number(this.config.get('CHAT_MAX_LENGTH', 500));
    const trimmed = (params.content || '').trim();
    if (!trimmed) throw new BadRequestException('Empty message');
    if (trimmed.length > maxLen) {
      throw new BadRequestException(`Message too long (max ${maxLen})`);
    }

    const user = await this.usersService.findById(params.senderId);
    const filtered = filterProfanity(trimmed);
    const msg = await this.messages.save(
      this.messages.create({
        matchRoomId: room.id,
        senderId: params.senderId,
        nickname: user?.nickname ?? null,
        content: filtered,
        type: 'user',
      }),
    );
    return this.toDto(msg);
  }

  /** Pure helper for unit tests */
  validateContent(content: string, maxLen = 500): string {
    const trimmed = (content || '').trim();
    if (!trimmed) throw new BadRequestException('Empty message');
    if (trimmed.length > maxLen) {
      throw new BadRequestException(`Message too long (max ${maxLen})`);
    }
    return filterProfanity(trimmed);
  }

  async systemMessage(matchRoomId: string, content: string) {
    const msg = await this.messages.save(
      this.messages.create({
        matchRoomId,
        senderId: null,
        nickname: null,
        content,
        type: 'system',
      }),
    );
    return this.toDto(msg);
  }

  async getBlockedForUser(userId: string) {
    const rows = await this.blocks.find({ where: { blockerId: userId } });
    return new Set(rows.map((r) => r.blockedId));
  }

  /** Filter recipients: don't send to users who blocked sender or were blocked by sender */
  async filterRecipients(participantIds: string[], senderId: string) {
    const blocks = await this.blocks.find({
      where: [
        { blockerId: senderId, blockedId: In(participantIds) },
        { blockerId: In(participantIds), blockedId: senderId },
      ],
    });
    const hide = new Set<string>();
    for (const b of blocks) {
      if (b.blockerId === senderId) hide.add(b.blockedId);
      if (b.blockedId === senderId) hide.add(b.blockerId);
    }
    return participantIds.filter((id) => id !== senderId || true).filter((id) => !hide.has(id) || id === senderId);
  }

  toDto(m: ChatMessage) {
    return {
      id: m.id,
      matchRoomId: m.matchRoomId,
      senderId: m.senderId,
      nickname: m.nickname,
      content: m.content,
      type: m.type,
      createdAt: m.createdAt,
    };
  }
}
