import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  Index,
} from 'typeorm';

export type QueueStatus = 'queued' | 'searching' | 'matched' | 'cancelled' | 'expired';

@Entity('matching_queue')
export class MatchingQueue {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index()
  @Column({ type: 'uuid' })
  userId: string;

  @Index()
  @Column({ type: 'uuid' })
  gameId: string;

  /** play style tags e.g. casual, ranked, mic_required */
  @Column({ type: 'simple-array' })
  playStyles: string[];

  @Column({ type: 'varchar', length: 32, default: 'queued' })
  status: QueueStatus;

  @Column({ type: 'uuid', nullable: true })
  matchRoomId: string | null;

  @CreateDateColumn()
  createdAt: Date;

  @Column({ type: 'timestamptz', nullable: true })
  matchedAt: Date | null;
}
