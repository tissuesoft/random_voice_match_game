import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AccessToken } from 'livekit-server-sdk';

@Injectable()
export class VoiceService {
  private readonly logger = new Logger(VoiceService.name);

  constructor(private readonly config: ConfigService) {}

  getUrl() {
    return this.config.get<string>('LIVEKIT_URL', 'ws://localhost:7880');
  }

  async createToken(roomName: string, identity: string, name: string) {
    const apiKey = this.config.get<string>('LIVEKIT_API_KEY', 'devkey');
    const apiSecret = this.config.get<string>('LIVEKIT_API_SECRET', 'secret');

    const at = new AccessToken(apiKey, apiSecret, {
      identity,
      name,
      ttl: '2h',
    });
    at.addGrant({
      roomJoin: true,
      room: roomName,
      canPublish: true,
      canSubscribe: true,
    });

    const token = await at.toJwt();
    this.logger.debug(`Issued LiveKit token for ${identity} → ${roomName}`);
    return token;
  }

  async issueForUser(params: {
    roomName: string;
    userId: string;
    nickname: string;
  }) {
    const token = await this.createToken(
      params.roomName,
      params.userId,
      params.nickname,
    );
    return {
      url: this.getUrl(),
      token,
      roomName: params.roomName,
    };
  }
}
