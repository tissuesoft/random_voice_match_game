import { Controller, Get, Param, UseGuards } from '@nestjs/common';
import { ChatService } from './chat.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { User } from '../../database/entities';

@Controller('chat')
@UseGuards(JwtAuthGuard)
export class ChatController {
  constructor(private readonly chatService: ChatService) {}

  @Get('rooms/:matchRoomId/history')
  history(
    @CurrentUser() user: User,
    @Param('matchRoomId') matchRoomId: string,
  ) {
    return this.chatService.getHistory(matchRoomId, user.id);
  }
}
