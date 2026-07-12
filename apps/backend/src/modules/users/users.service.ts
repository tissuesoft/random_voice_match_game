import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User, AuthProvider } from '../../database/entities/user.entity';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User) private readonly users: Repository<User>,
  ) {}

  findById(id: string) {
    return this.users.findOne({ where: { id } });
  }

  findByEmail(email: string) {
    return this.users.findOne({ where: { email } });
  }

  findByProvider(provider: AuthProvider, providerId: string) {
    return this.users.findOne({ where: { provider, providerId } });
  }

  createLocal(data: {
    email: string;
    passwordHash: string;
    nickname: string;
  }) {
    const user = this.users.create({
      ...data,
      provider: 'local',
      profileCompleted: false,
      country: 'KR',
      language: 'ko',
    });
    return this.users.save(user);
  }

  createOAuth(data: {
    email: string | null;
    provider: AuthProvider;
    providerId: string;
    nickname: string;
  }) {
    const user = this.users.create({
      ...data,
      passwordHash: null,
      profileCompleted: false,
      country: 'KR',
      language: 'ko',
    });
    return this.users.save(user);
  }

  async linkGoogle(userId: string, providerId: string) {
    await this.users.update(userId, {
      provider: 'google',
      providerId,
    });
  }

  async update(userId: string, partial: Partial<User>) {
    await this.users.update(userId, partial);
    return this.findById(userId);
  }

  findByIds(ids: string[]) {
    if (!ids.length) return Promise.resolve([]);
    return this.users
      .createQueryBuilder('u')
      .where('u.id IN (:...ids)', { ids })
      .getMany();
  }
}
