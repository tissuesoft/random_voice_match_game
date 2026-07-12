import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { MatchingService } from './matching.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { User } from '../../database/entities';
import { StartMatchDto } from './dto/start-match.dto';

@Controller('matching')
@UseGuards(JwtAuthGuard)
export class MatchingController {
  constructor(private readonly matchingService: MatchingService) {}

  @Post('start')
  start(@CurrentUser() user: User, @Body() dto: StartMatchDto) {
    return this.matchingService.start(user.id, dto);
  }

  @Post('cancel')
  cancel(@CurrentUser() user: User) {
    return this.matchingService.cancel(user.id);
  }

  @Get('status')
  status(@CurrentUser() user: User) {
    return this.matchingService.getStatus(user.id);
  }

  @Get('rooms/:id')
  room(@Param('id') id: string) {
    return this.matchingService.getRoom(id);
  }

  @Post('rooms/:id/leave')
  leave(@CurrentUser() user: User, @Param('id') id: string) {
    return this.matchingService.leaveRoom(user.id, id);
  }
}
