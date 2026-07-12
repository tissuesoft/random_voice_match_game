import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
  Index,
} from 'typeorm';
import { User } from './user.entity';

@Entity('recent_matches')
export class RecentMatch {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index()
  @Column({ type: 'uuid' })
  userId: string;

  @Column({ type: 'uuid' })
  gameId: string;

  @Column({ type: 'uuid' })
  matchRoomId: string;

  @Column({ type: 'uuid', nullable: true })
  partnerId: string | null;

  @CreateDateColumn()
  createdAt: Date;

  @ManyToOne(() => User, (u) => u.recentMatches, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'userId' })
  user: User;
}
