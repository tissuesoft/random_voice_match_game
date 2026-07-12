import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

/**
 * Firebase Cloud Messaging stub — structure only for MVP.
 * Wire FCM_SERVER_KEY / Admin SDK in V2.
 */
@Injectable()
export class PushService {
  private readonly logger = new Logger(PushService.name);

  constructor(private readonly config: ConfigService) {}

  isEnabled() {
    return this.config.get('FCM_ENABLED') === 'true';
  }

  async sendToUser(userId: string, title: string, body: string) {
    if (!this.isEnabled()) {
      this.logger.debug(`[FCM stub] skip push to ${userId}: ${title} — ${body}`);
      return { ok: false, stub: true };
    }
    // V2: admin.messaging().send({ token, notification: { title, body } })
    return { ok: true, stub: false };
  }
}
