import { Controller, Get, Post, Delete, Param, Body, Query, UseGuards, Request } from '@nestjs/common';
import { MessageService } from './message.service';
import { SendMessageDto } from './dto/message.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@Controller('api/messages')
@UseGuards(JwtAuthGuard)
export class MessageController {
  constructor(private messageService: MessageService) {}

  @Post()
  async sendMessage(@Body() sendMessageDto: SendMessageDto, @Request() req) {
    return this.messageService.sendMessage(sendMessageDto, req.user.userId);
  }

  @Get(':chatId')
  async getMessages(
    @Param('chatId') chatId: string,
    @Query('page') page: number = 1,
    @Query('limit') limit: number = 50,
    @Request() req,
  ) {
    return this.messageService.getMessages(chatId, req.user.userId, page, limit);
  }

  @Post(':chatId/:messageId/read')
  async markAsRead(
    @Param('chatId') chatId: string,
    @Param('messageId') messageId: string,
    @Request() req,
  ) {
    return this.messageService.markAsRead(chatId, messageId, req.user.userId);
  }

  @Delete(':messageId')
  async deleteMessage(@Param('messageId') messageId: string, @Request() req) {
    return this.messageService.deleteMessage(messageId, req.user.userId);
  }

  @Get(':chatId/unread')
  async getUnreadCount(@Param('chatId') chatId: string, @Request() req) {
    const count = await this.messageService.getUnreadCount(chatId, req.user.userId);
    return { unreadCount: count };
  }
}