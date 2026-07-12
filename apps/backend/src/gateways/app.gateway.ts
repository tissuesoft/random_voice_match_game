import {
  ConnectedSocket,
  MessageBody,
  OnGatewayConnection,
  OnGatewayDisconnect,
  OnGatewayInit,
  SubscribeMessage,
  WebSocketGateway,
  WebSocketServer,
} from '@nestjs/websockets';
import { Logger } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Server, Socket } from 'socket.io';
import { MatchingService, MatchStatusEvent } from '../modules/matching/matching.service';
import { ChatService } from '../modules/chat/chat.service';
import { UsersService } from '../modules/users/users.service';

type AuthedSocket = Socket & { userId?: string };

@WebSocketGateway({
  cors: { origin: '*' },
  namespace: '/',
})
export class AppGateway
  implements OnGatewayInit, OnGatewayConnection, OnGatewayDisconnect
{
  @WebSocketServer()
  server: Server;

  private readonly logger = new Logger(AppGateway.name);
  /** userId → socket ids */
  private readonly sockets = new Map<string, Set<string>>();

  constructor(
    private readonly jwtService: JwtService,
    private readonly matchingService: MatchingService,
    private readonly chatService: ChatService,
    private readonly usersService: UsersService,
  ) {}

  afterInit() {
    this.matchingService.on('status', (event: MatchStatusEvent) => {
      this.emitToUser(event.userId, 'match:status', event);
    });
    this.logger.log('Socket gateway initialized');
  }

  async handleConnection(client: AuthedSocket) {
    try {
      const token =
        (client.handshake.auth?.token as string) ||
        (client.handshake.headers.authorization?.replace('Bearer ', '') ?? '');
      if (!token) {
        client.disconnect();
        return;
      }
      const payload = this.jwtService.verify<{ sub: string }>(token);
      client.userId = payload.sub;
      if (!this.sockets.has(payload.sub)) {
        this.sockets.set(payload.sub, new Set());
      }
      this.sockets.get(payload.sub)!.add(client.id);
      client.join(`user:${payload.sub}`);
      this.logger.debug(`Connected ${payload.sub} (${client.id})`);
    } catch {
      client.disconnect();
    }
  }

  handleDisconnect(client: AuthedSocket) {
    if (!client.userId) return;
    const set = this.sockets.get(client.userId);
    set?.delete(client.id);
    if (set && set.size === 0) this.sockets.delete(client.userId);
  }

  private emitToUser(userId: string, event: string, data: unknown) {
    this.server.to(`user:${userId}`).emit(event, data);
  }

  // ── Matching ──────────────────────────────────────────

  @SubscribeMessage('match:start')
  async onMatchStart(
    @ConnectedSocket() client: AuthedSocket,
    @MessageBody() body: { gameId: string; playStyles: string[] },
  ) {
    if (!client.userId) return { error: 'unauthorized' };
    return this.matchingService.start(client.userId, body);
  }

  @SubscribeMessage('match:cancel')
  async onMatchCancel(@ConnectedSocket() client: AuthedSocket) {
    if (!client.userId) return { error: 'unauthorized' };
    await this.matchingService.cancel(client.userId);
    return { ok: true };
  }

  @SubscribeMessage('match:joined')
  async onMatchJoined(
    @ConnectedSocket() client: AuthedSocket,
    @MessageBody() body: { matchRoomId: string },
  ) {
    if (!client.userId) return { error: 'unauthorized' };
    this.matchingService.emitStatus({
      userId: client.userId,
      status: 'joined',
      matchRoomId: body.matchRoomId,
    });
    return { ok: true };
  }

  // ── Chat ──────────────────────────────────────────────

  @SubscribeMessage('chat:join')
  async onChatJoin(
    @ConnectedSocket() client: AuthedSocket,
    @MessageBody() body: { matchRoomId: string },
  ) {
    if (!client.userId) return { event: 'chat:error', data: { message: 'unauthorized' } };
    try {
      const room = await this.chatService.assertParticipant(
        body.matchRoomId,
        client.userId,
      );
      const roomKey = `chat:${body.matchRoomId}`;
      await client.join(roomKey);

      const user = await this.usersService.findById(client.userId);
      const nickname = user?.nickname || '익명';
      const sys = await this.chatService.systemMessage(
        body.matchRoomId,
        `${nickname}님이 입장했습니다`,
      );
      this.server.to(roomKey).emit('chat:message', sys);

      const history = await this.chatService.getHistory(
        body.matchRoomId,
        client.userId,
      );
      client.emit('chat:history', history);

      this.matchingService.emitStatus({
        userId: client.userId,
        status: 'joined',
        matchRoomId: body.matchRoomId,
      });

      return { ok: true, participants: room.participantIds };
    } catch (e) {
      const message = e instanceof Error ? e.message : 'join failed';
      client.emit('chat:error', { message });
      return { error: message };
    }
  }

  @SubscribeMessage('chat:leave')
  async onChatLeave(
    @ConnectedSocket() client: AuthedSocket,
    @MessageBody() body: { matchRoomId: string },
  ) {
    if (!client.userId) return;
    const roomKey = `chat:${body.matchRoomId}`;
    const user = await this.usersService.findById(client.userId);
    const nickname = user?.nickname || '익명';
    try {
      const sys = await this.chatService.systemMessage(
        body.matchRoomId,
        `${nickname}님이 퇴장했습니다`,
      );
      this.server.to(roomKey).emit('chat:message', sys);
    } catch {
      /* room may already be closed */
    }
    await client.leave(roomKey);
    return { ok: true };
  }

  @SubscribeMessage('chat:send')
  async onChatSend(
    @ConnectedSocket() client: AuthedSocket,
    @MessageBody() body: { matchRoomId: string; content: string },
  ) {
    if (!client.userId) {
      client.emit('chat:error', { message: 'unauthorized' });
      return;
    }
    try {
      const msg = await this.chatService.send({
        matchRoomId: body.matchRoomId,
        senderId: client.userId,
        content: body.content,
      });
      const roomKey = `chat:${body.matchRoomId}`;
      // Broadcast to room; clients filter blocked senders locally / via history filter
      this.server.to(roomKey).emit('chat:message', msg);
      return msg;
    } catch (e) {
      const message = e instanceof Error ? e.message : 'send failed';
      client.emit('chat:error', { message });
      return { error: message };
    }
  }

  @SubscribeMessage('chat:history')
  async onChatHistory(
    @ConnectedSocket() client: AuthedSocket,
    @MessageBody() body: { matchRoomId: string },
  ) {
    if (!client.userId) return;
    try {
      const history = await this.chatService.getHistory(
        body.matchRoomId,
        client.userId,
      );
      client.emit('chat:history', history);
      return history;
    } catch (e) {
      const message = e instanceof Error ? e.message : 'history failed';
      client.emit('chat:error', { message });
    }
  }
}
