import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  OneToOne,
  JoinColumn,
} from 'typeorm';
import { MatchRoom } from './match-room.entity';

export type VoiceRoomStatus = 'open' | 'closed';

@Entity('voice_rooms')
export class VoiceRoom {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid', unique: true })
  matchRoomId: string;

  /** LiveKit room name */
  @Column({ type: 'varchar', length: 128 })
  livekitRoomName: string;

  @Column({ type: 'varchar', length: 32, default: 'open' })
  status: VoiceRoomStatus;

  @CreateDateColumn()
  createdAt: Date;

  @Column({ type: 'timestamptz', nullable: true })
  closedAt: Date | null;

  @OneToOne(() => MatchRoom, (mr) => mr.voiceRoom, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'matchRoomId' })
  matchRoom: MatchRoom;
}
