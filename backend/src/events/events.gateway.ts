import {
  WebSocketGateway,
  WebSocketServer,
  OnGatewayConnection,
  OnGatewayDisconnect,
  SubscribeMessage,
  MessageBody,
  ConnectedSocket,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';
import { EventsService } from './events.service';

@WebSocketGateway({
  cors: {
    origin: '*',
  },
})
export class EventsGateway implements OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer()
  server: Server;

  constructor(private eventsService: EventsService) {}

  async handleConnection(client: Socket) {
    console.log(`Client connected: ${client.id}`);
    // Handle connection - can add authentication here
  }

  async handleDisconnect(client: Socket) {
    console.log(`Client disconnected: ${client.id}`);
  }

  @SubscribeMessage('join_chat')
  handleJoinChat(
    @MessageBody() data: { chatId: string; userId: string },
    @ConnectedSocket() client: Socket,
  ) {
    client.join(data.chatId);
    console.log(`User ${data.userId} joined chat ${data.chatId}`);
    return { event: 'joined', room: data.chatId };
  }

  @SubscribeMessage('leave_chat')
  handleLeaveChat(
    @MessageBody() data: { chatId: string; userId: string },
    @ConnectedSocket() client: Socket,
  ) {
    client.leave(data.chatId);
    console.log(`User ${data.userId} left chat ${data.chatId}`);
    return { event: 'left', room: data.chatId };
  }

  @SubscribeMessage('send_message')
  handleMessage(
    @MessageBody() data: { chatId: string; senderId: string; message: any },
  ) {
    // Broadcast message to all users in the chat room
    this.server.to(data.chatId).emit('receive_message', data.message);
    return { event: 'message_sent', message: data.message };
  }

  @SubscribeMessage('typing')
  handleTyping(
    @MessageBody() data: { chatId: string; userId: string; isTyping: boolean },
  ) {
    this.server.to(data.chatId).emit('user_typing', {
      userId: data.userId,
      isTyping: data.isTyping,
    });
    return { event: 'typing_status', isTyping: data.isTyping };
  }

  @SubscribeMessage('mark_read')
  handleMarkRead(
    @MessageBody() data: { chatId: string; userId: string; messageId: string },
  ) {
    this.server.to(data.chatId).emit('message_read', {
      messageId: data.messageId,
      userId: data.userId,
    });
    return { event: 'marked_read' };
  }

  // Send notification to a specific user
  sendToUser(userId: string, event: string, data: any) {
    this.server.to(`user_${userId}`).emit(event, data);
  }

  // Join user to their personal room for notifications
  @SubscribeMessage('register_user')
  handleRegisterUser(
    @MessageBody() data: { userId: string },
    @ConnectedSocket() client: Socket,
  ) {
    client.join(`user_${data.userId}`);
    console.log(`User ${data.userId} registered for notifications`);
    return { event: 'registered', userId: data.userId };
  }
}