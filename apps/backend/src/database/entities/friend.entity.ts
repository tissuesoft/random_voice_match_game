import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
  Unique,
} from 'typeorm';
import { User } from './user.entity';

export type FriendStatus = 'pending' | 'accepted' | 'rejected';

@Entity('friends')
@Unique(['requesterId', 'addresseeId'])
export class Friend {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid' })
  requesterId: string;

  @Column({ type: 'uuid' })
  addresseeId: string;

  @Column({ type: 'varchar', length: 32, default: 'pending' })
  status: FriendStatus;

  @CreateDateColumn()
  createdAt: Date;

  @ManyToOne(() => User, (u) => u.sentFriendRequests, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'requesterId' })
  requester: User;

  @ManyToOne(() => User, (u) => u.receivedFriendRequests, {
    onDelete: 'CASCADE',
  })
  @JoinColumn({ name: 'addresseeId' })
  addressee: User;
}
