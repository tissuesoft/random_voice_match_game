import { Module } from '@nestjs/common';
import { AppGateway } from './app.gateway';
import { MatchingModule } from '../modules/matching/matching.module';
import { ChatModule } from '../modules/chat/chat.module';
import { UsersModule } from '../modules/users/users.module';
import { AuthModule } from '../modules/auth/auth.module';

@Module({
  imports: [MatchingModule, ChatModule, UsersModule, AuthModule],
  providers: [AppGateway],
})
export class GatewayModule {}
