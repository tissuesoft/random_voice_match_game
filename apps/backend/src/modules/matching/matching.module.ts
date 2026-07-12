import { Module, forwardRef } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import {
  MatchingQueue,
  MatchRoom,
  VoiceRoom,
  RecentMatch,
  Block,
} from '../../database/entities';
import { MatchingService } from './matching.service';
import { MatchingController } from './matching.controller';
import { VoiceModule } from '../voice/voice.module';
import { UsersModule } from '../users/users.module';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      MatchingQueue,
      MatchRoom,
      VoiceRoom,
      RecentMatch,
      Block,
    ]),
    forwardRef(() => VoiceModule),
    UsersModule,
  ],
  controllers: [MatchingController],
  providers: [MatchingService],
  exports: [MatchingService],
})
export class MatchingModule {}
