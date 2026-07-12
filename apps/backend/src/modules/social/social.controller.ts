import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Post,
  UseGuards,
} from '@nestjs/common';
import { SocialService } from './social.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { User } from '../../database/entities';
import { BlockDto, FriendRequestDto, ReportDto } from './dto/social.dto';

@Controller('social')
@UseGuards(JwtAuthGuard)
export class SocialController {
  constructor(private readonly socialService: SocialService) {}

  @Post('friends')
  addFriend(@CurrentUser() user: User, @Body() dto: FriendRequestDto) {
    return this.socialService.addFriend(user.id, dto);
  }

  @Post('friends/:id/accept')
  accept(@CurrentUser() user: User, @Param('id') id: string) {
    return this.socialService.acceptFriend(user.id, id);
  }

  @Get('friends')
  friends(@CurrentUser() user: User) {
    return this.socialService.listFriends(user.id);
  }

  @Post('reports')
  report(@CurrentUser() user: User, @Body() dto: ReportDto) {
    return this.socialService.report(user.id, dto);
  }

  @Post('blocks')
  block(@CurrentUser() user: User, @Body() dto: BlockDto) {
    return this.socialService.block(user.id, dto);
  }

  @Delete('blocks/:blockedId')
  unblock(@CurrentUser() user: User, @Param('blockedId') blockedId: string) {
    return this.socialService.unblock(user.id, blockedId);
  }

  @Get('blocks')
  blocks(@CurrentUser() user: User) {
    return this.socialService.listBlocks(user.id);
  }
}
