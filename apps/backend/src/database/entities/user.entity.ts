import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  OneToMany,
  Index,
} from 'typeorm';
import { GameProfile } from './game-profile.entity';
import { Friend } from './friend.entity';
import { Report } from './report.entity';
import { Block } from './block.entity';
import { RecentMatch } from './recent-match.entity';

export type AuthProvider = 'local' | 'google';
export type Gender = 'male' | 'female' | 'other' | 'prefer_not' | null;

@Entity('users')
export class User {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index({ unique: true })
  @Column({ type: 'varchar', length: 255, nullable: true })
  email: string | null;

  @Column({ type: 'varchar', length: 255, nullable: true })
  passwordHash: string | null;

  @Column({ type: 'varchar', length: 32, default: 'local' })
  provider: AuthProvider;

  @Column({ type: 'varchar', length: 255, nullable: true })
  providerId: string | null;

  @Column({ type: 'varchar', length: 40, nullable: true })
  nickname: string | null;

  @Column({ type: 'int', nullable: true })
  age: number | null;

  @Column({ type: 'varchar', length: 32, nullable: true })
  gender: Gender;

  @Column({ type: 'varchar', length: 8, default: 'KR' })
  country: string;

  @Column({ type: 'varchar', length: 16, default: 'ko' })
  language: string;

  @Column({ type: 'boolean', default: false })
  profileCompleted: boolean;

  @Column({ type: 'simple-array', nullable: true })
  favoriteGameIds: string[] | null;

  @Column({ type: 'boolean', default: false })
  isBanned: boolean;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;

  @OneToMany(() => GameProfile, (gp) => gp.user)
  gameProfiles: GameProfile[];

  @OneToMany(() => Friend, (f) => f.requester)
  sentFriendRequests: Friend[];

  @OneToMany(() => Friend, (f) => f.addressee)
  receivedFriendRequests: Friend[];

  @OneToMany(() => Report, (r) => r.reporter)
  reportsFiled: Report[];

  @OneToMany(() => Block, (b) => b.blocker)
  blocks: Block[];

  @OneToMany(() => RecentMatch, (rm) => rm.user)
  recentMatches: RecentMatch[];
}
