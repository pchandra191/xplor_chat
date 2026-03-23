import { Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';

@Injectable()
export class EventsService {
  constructor(private jwtService: JwtService) {}

  // Validate JWT token from Socket.IO connection
  async validateToken(token: string): Promise<any> {
    try {
      return this.jwtService.verify(token);
    } catch (error) {
      return null;
    }
  }

  // Helper methods for sending real-time notifications
  async sendNotification(userId: string, notification: any): Promise<void> {
    // This will be called from other services to send notifications
    // Implementation depends on the gateway
    console.log(`Sending notification to user ${userId}:`, notification);
  }

  async broadcastToChat(chatId: string, event: string, data: any): Promise<void> {
    console.log(`Broadcasting to chat ${chatId}:`, { event, data });
  }
}