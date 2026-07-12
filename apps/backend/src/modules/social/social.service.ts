import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Friend, Report, Block } from '../../database/entities';
import { UsersService } from '../users/users.service';
import { BlockDto, FriendRequestDto, ReportDto } from './dto/social.dto';

@Injectable()
export class SocialService {
  constructor(
    @InjectRepository(Friend) private readonly friends: Repository<Friend>,
    @InjectRepository(Report) private readonly reports: Repository<Report>,
    @InjectRepository(Block) private readonly blocks: Repository<Block>,
    private readonly usersService: UsersService,
  ) {}

  async addFriend(userId: string, dto: FriendRequestDto) {
    if (userId === dto.addresseeId) {
      throw new BadRequestException('Cannot friend yourself');
    }
    const target = await this.usersService.findById(dto.addresseeId);
    if (!target) throw new NotFoundException('User not found');

    const existing = await this.friends.findOne({
      where: [
        { requesterId: userId, addresseeId: dto.addresseeId },
        { requesterId: dto.addresseeId, addresseeId: userId },
      ],
    });
    if (existing) {
      if (existing.status === 'accepted') {
        throw new ConflictException('Already friends');
      }
      if (existing.requesterId === dto.addresseeId) {
        existing.status = 'accepted';
        return this.friends.save(existing);
      }
      throw new ConflictException('Request already pending');
    }

    return this.friends.save(
      this.friends.create({
        requesterId: userId,
        addresseeId: dto.addresseeId,
        status: 'pending',
      }),
    );
  }

  async acceptFriend(userId: string, friendId: string) {
    const row = await this.friends.findOne({ where: { id: friendId } });
    if (!row || row.addresseeId !== userId) {
      throw new NotFoundException('Friend request not found');
    }
    row.status = 'accepted';
    return this.friends.save(row);
  }

  async listFriends(userId: string) {
    const rows = await this.friends.find({
      where: [
        { requesterId: userId, status: 'accepted' },
        { addresseeId: userId, status: 'accepted' },
      ],
    });
    const ids = rows.map((r) =>
      r.requesterId === userId ? r.addresseeId : r.requesterId,
    );
    const users = await this.usersService.findByIds(ids);
    return users.map((u) => ({
      id: u.id,
      nickname: u.nickname,
      country: u.country,
    }));
  }

  async report(userId: string, dto: ReportDto) {
    if (userId === dto.reportedId) {
      throw new BadRequestException('Cannot report yourself');
    }
    return this.reports.save(
      this.reports.create({
        reporterId: userId,
        reportedId: dto.reportedId,
        matchRoomId: dto.matchRoomId ?? null,
        reason: dto.reason,
        detail: dto.detail ?? null,
      }),
    );
  }

  async block(userId: string, dto: BlockDto) {
    if (userId === dto.blockedId) {
      throw new BadRequestException('Cannot block yourself');
    }
    const existing = await this.blocks.findOne({
      where: { blockerId: userId, blockedId: dto.blockedId },
    });
    if (existing) return existing;
    return this.blocks.save(
      this.blocks.create({ blockerId: userId, blockedId: dto.blockedId }),
    );
  }

  async unblock(userId: string, blockedId: string) {
    await this.blocks.delete({ blockerId: userId, blockedId });
    return { ok: true };
  }

  async listBlocks(userId: string) {
    return this.blocks.find({ where: { blockerId: userId } });
  }
}
