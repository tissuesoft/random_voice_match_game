import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
  Index,
} from 'typeorm';
import { MatchRoom } from './match-room.entity';
import { User } from './user.entity';

@Entity('chat_messages')
export class ChatMessage {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index()
  @Column({ type: 'uuid' })
  matchRoomId: string;

  @Column({ type: 'uuid', nullable: true })
  senderId: string | null;

  @Column({ type: 'varchar', length: 40, nullable: true })
  nickname: string | null;

  @Column({ type: 'text' })
  content: string;

  /** user | system */
  @Column({ type: 'varchar', length: 16, default: 'user' })
  type: 'user' | 'system';

  @CreateDateColumn()
  createdAt: Date;

  @ManyToOne(() => MatchRoom, (mr) => mr.messages, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'matchRoomId' })
  matchRoom: MatchRoom;

  @ManyToOne(() => User, { onDelete: 'SET NULL', nullable: true })
  @JoinColumn({ name: 'senderId' })
  sender: User | null;
}
