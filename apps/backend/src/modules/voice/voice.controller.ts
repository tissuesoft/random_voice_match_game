import { Controller, Get, Param, UseGuards } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { VoiceService } from './voice.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { User, VoiceRoom } from '../../database/entities';
import { NotFoundException, ForbiddenException } from '@nestjs/common';
import { MatchRoom } from '../../database/entities';

@Controller('voice')
@UseGuards(JwtAuthGuard)
export class VoiceController {
  constructor(
    private readonly voiceService: VoiceService,
    @InjectRepository(VoiceRoom)
    private readonly voiceRooms: Repository<VoiceRoom>,
    @InjectRepository(MatchRoom)
    private readonly matchRooms: Repository<MatchRoom>,
  ) {}

  @Get('rooms/:matchRoomId/token')
  async token(
    @CurrentUser() user: User,
    @Param('matchRoomId') matchRoomId: string,
  ) {
    const match = await this.matchRooms.findOne({ where: { id: matchRoomId } });
    if (!match) throw new NotFoundException('Match room not found');
    if (!match.participantIds.includes(user.id)) {
      throw new ForbiddenException('Not a participant');
    }
    const voice = await this.voiceRooms.findOne({ where: { matchRoomId } });
    if (!voice || voice.status !== 'open') {
      throw new NotFoundException('Voice room closed');
    }
    return this.voiceService.issueForUser({
      roomName: voice.livekitRoomName,
      userId: user.id,
      nickname: user.nickname || user.id.slice(0, 8),
    });
  }
}
