import { Injectable, OnModuleInit, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { Game } from '../entities/game.entity';
import { User } from '../entities/user.entity';
import { SEED_GAMES } from '../../common/utils/constants';

@Injectable()
export class SeedService implements OnModuleInit {
  private readonly logger = new Logger(SeedService.name);

  constructor(
    @InjectRepository(Game) private readonly games: Repository<Game>,
    @InjectRepository(User) private readonly users: Repository<User>,
  ) {}

  async onModuleInit() {
    await this.seedGames();
    await this.seedDemoUsers();
  }

  private async seedGames() {
    for (const g of SEED_GAMES) {
      const existing = await this.games.findOne({ where: { slug: g.slug } });
      if (!existing) {
        await this.games.save(this.games.create({ ...g, isActive: true }));
        this.logger.log(`Seeded game: ${g.slug}`);
      }
    }
  }

  private async seedDemoUsers() {
    const demos = [
      {
        email: 'demo1@gamelink.local',
        password: 'password123',
        nickname: '데모플레이어1',
      },
      {
        email: 'demo2@gamelink.local',
        password: 'password123',
        nickname: '데모플레이어2',
      },
    ];

    for (const d of demos) {
      const exists = await this.users.findOne({ where: { email: d.email } });
      if (!exists) {
        const passwordHash = await bcrypt.hash(d.password, 10);
        await this.users.save(
          this.users.create({
            email: d.email,
            passwordHash,
            provider: 'local',
            nickname: d.nickname,
            age: 22,
            gender: 'prefer_not',
            country: 'KR',
            language: 'ko',
            profileCompleted: true,
          }),
        );
        this.logger.log(`Seeded demo user: ${d.email}`);
      }
    }
  }
}
