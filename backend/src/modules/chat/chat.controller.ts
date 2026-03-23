import { Controller, Get, Post, Put, Delete, Param, Body, UseGuards, Request } from '@nestjs/common';
import { ChatService } from './chat.service';
import { CreateChatDto, UpdateChatDto } from './dto/chat.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@Controller('api/chats')
@UseGuards(JwtAuthGuard)
export class ChatController {
  constructor(private chatService: ChatService) {}

  @Post()
  async createChat(@Body() createChatDto: CreateChatDto, @Request() req) {
    return this.chatService.createChat(createChatDto, req.user.userId);
  }

  @Get()
  async getChats(@Request() req) {
    return this.chatService.getChats(req.user.userId);
  }

  @Get(':id')
  async getChatById(@Param('id') id: string, @Request() req) {
    return this.chatService.getChatById(id, req.user.userId);
  }

  @Put(':id')
  async updateChat(
    @Param('id') id: string,
    @Body() updateChatDto: UpdateChatDto,
    @Request() req,
  ) {
    return this.chatService.updateChat(id, req.user.userId, updateChatDto);
  }

  @Delete(':id')
  async deleteChat(@Param('id') id: string, @Request() req) {
    return this.chatService.deleteChat(id, req.user.userId);
  }

  @Post(':id/participants')
  async addParticipant(
    @Param('id') id: string,
    @Body('participantId') participantId: string,
    @Request() req,
  ) {
    return this.chatService.addParticipant(id, req.user.userId, participantId);
  }

  @Delete(':id/participants/:participantId')
  async removeParticipant(
    @Param('id') id: string,
    @Param('participantId') participantId: string,
    @Request() req,
  ) {
    return this.chatService.removeParticipant(id, req.user.userId, participantId);
  }
}