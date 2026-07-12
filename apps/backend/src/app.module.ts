import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import {
  User,
  Game,
  GameProfile,
  MatchingQueue,
  MatchRoom,
  VoiceRoom,
  ChatMessage,
  Friend,
  Report,
  Block,
  Ban,
  RecentMatch,
} from './database/entities';
import { SeedModule } from './database/seeds/seed.module';
import { AuthModule } from './modules/auth/auth.module';
import { UsersModule } from './modules/users/users.module';
import { ProfileModule } from './modules/profile/profile.module';
import { GamesModule } from './modules/games/games.module';
import { MatchingModule } from './modules/matching/matching.module';
import { VoiceModule } from './modules/voice/voice.module';
import { ChatModule } from './modules/chat/chat.module';
import { SocialModule } from './modules/social/social.module';
import { PushModule } from './modules/push/push.module';
import { GatewayModule } from './gateways/gateway.module';
import { HealthController } from './modules/health.controller';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: ['.env', '../../.env'],
    }),
    TypeOrmModule.forRootAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        type: 'postgres',
        host: config.get('DATABASE_HOST', 'localhost'),
        port: Number(config.get('DATABASE_PORT', 5432)),
        username: config.get('DATABASE_USER', 'gamelink'),
        password: config.get('DATABASE_PASSWORD', 'gamelink'),
        database: config.get('DATABASE_NAME', 'gamelink'),
        entities: [
          User,
          Game,
          GameProfile,
          MatchingQueue,
          MatchRoom,
          VoiceRoom,
          ChatMessage,
          Friend,
          Report,
          Block,
          Ban,
          RecentMatch,
        ],
        synchronize: config.get('NODE_ENV') !== 'production',
        logging: config.get('NODE_ENV') === 'development',
      }),
    }),
    SeedModule,
    UsersModule,
    AuthModule,
    ProfileModule,
    GamesModule,
    MatchingModule,
    VoiceModule,
    ChatModule,
    SocialModule,
    PushModule,
    GatewayModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
