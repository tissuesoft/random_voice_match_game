import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  OneToOne,
  OneToMany,
} from 'typeorm';
import { VoiceRoom } from './voice-room.entity';
import { ChatMessage } from './chat-message.entity';

export type MatchRoomStatus = 'active' | 'ended';

@Entity('match_rooms')
export class MatchRoom {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid' })
  gameId: string;

  /** participant user ids (MVP: typically 2; model allows N for party expansion) */
  @Column({ type: 'simple-array' })
  participantIds: string[];

  @Column({ type: 'simple-array', nullable: true })
  playStyles: string[] | null;

  @Column({ type: 'int', default: 2 })
  capacity: number;

  @Column({ type: 'varchar', length: 32, default: 'active' })
  status: MatchRoomStatus;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;

  @Column({ type: 'timestamptz', nullable: true })
  endedAt: Date | null;

  @OneToOne(() => VoiceRoom, (vr) => vr.matchRoom)
  voiceRoom: VoiceRoom;

  @OneToMany(() => ChatMessage, (m) => m.matchRoom)
  messages: ChatMessage[];
}
