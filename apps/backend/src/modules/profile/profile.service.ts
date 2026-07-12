import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { GameProfile, RecentMatch, User } from '../../database/entities';
import { UsersService } from '../users/users.service';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { AuthService } from '../auth/auth.service';

@Injectable()
export class ProfileService {
  constructor(
    private readonly usersService: UsersService,
    private readonly authService: AuthService,
    @InjectRepository(GameProfile)
    private readonly gameProfiles: Repository<GameProfile>,
    @InjectRepository(RecentMatch)
    private readonly recentMatches: Repository<RecentMatch>,
  ) {}

  async getProfile(userId: string) {
    const user = await this.usersService.findById(userId);
    if (!user) throw new NotFoundException('User not found');
    const profiles = await this.gameProfiles.find({
      where: { userId },
      relations: ['game'],
    });
    return {
      ...this.authService.sanitize(user),
      gameProfiles: profiles.map((p) => ({
        id: p.id,
        gameId: p.gameId,
        tier: p.tier,
        inGameName: p.inGameName,
        game: p.game
          ? { id: p.game.id, slug: p.game.slug, name: p.game.name, nameKo: p.game.nameKo }
          : null,
      })),
    };
  }

  async updateProfile(userId: string, dto: UpdateProfileDto) {
    const partial: Partial<User> = {};
    if (dto.nickname !== undefined) partial.nickname = dto.nickname;
    if (dto.age !== undefined) partial.age = dto.age;
    if (dto.gender !== undefined) partial.gender = dto.gender as User['gender'];
    if (dto.country !== undefined) partial.country = dto.country;
    if (dto.language !== undefined) partial.language = dto.language;
    if (dto.favoriteGameIds !== undefined) {
      partial.favoriteGameIds = dto.favoriteGameIds;
    }

    const user = await this.usersService.findById(userId);
    if (!user) throw new NotFoundException();

    const nickname = dto.nickname ?? user.nickname;
    const age = dto.age ?? user.age;
    if (nickname && age) {
      partial.profileCompleted = true;
    }

    await this.usersService.update(userId, partial);

    if (dto.gameProfiles?.length) {
      for (const gp of dto.gameProfiles) {
        const existing = await this.gameProfiles.findOne({
          where: { userId, gameId: gp.gameId },
        });
        if (existing) {
          existing.tier = gp.tier ?? existing.tier;
          existing.inGameName = gp.inGameName ?? existing.inGameName;
          await this.gameProfiles.save(existing);
        } else {
          await this.gameProfiles.save(
            this.gameProfiles.create({
              userId,
              gameId: gp.gameId,
              tier: gp.tier ?? null,
              inGameName: gp.inGameName ?? null,
            }),
          );
        }
      }
    }

    return this.getProfile(userId);
  }

  async getRecentGames(userId: string, limit = 10) {
    return this.recentMatches.find({
      where: { userId },
      order: { createdAt: 'DESC' },
      take: limit,
    });
  }
}
