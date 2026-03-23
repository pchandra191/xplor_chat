import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { Message } from './schemas/message.schema';
import { SendMessageDto } from './dto/message.dto';
import { ChatService } from '../chat/chat.service';

@Injectable()
export class MessageService {
  constructor(
    @InjectModel(Message.name) private messageModel: Model<Message>,
    private chatService: ChatService,
  ) {}

  async sendMessage(sendMessageDto: SendMessageDto, senderId: string): Promise<Message> {
    const { chatId, content, type, replyTo } = sendMessageDto;

    // Verify user is part of this chat
    await this.chatService.getChatById(chatId, senderId);

    const message = new this.messageModel({
      chatId: new Types.ObjectId(chatId),
      sender: new Types.ObjectId(senderId),
      content,
      type: type || 'text',
      replyTo: replyTo ? new Types.ObjectId(replyTo) : undefined,
      readBy: [new Types.ObjectId(senderId)],
    });

    const savedMessage = await message.save();

    // Update chat's lastMessageAt
    await this.chatService.getChatById(chatId, senderId); // Just to verify

    return savedMessage;
  }

  async getMessages(chatId: string, userId: string, page: number = 1, limit: number = 50): Promise<Message[]> {
    // Verify user is part of this chat
    await this.chatService.getChatById(chatId, userId);

    return this.messageModel
      .find({ chatId: new Types.ObjectId(chatId), isDeleted: false })
      .sort({ createdAt: -1 })
      .skip((page - 1) * limit)
      .limit(limit)
      .populate('sender', 'username profilePicture')
      .populate('replyTo');
  }

  async markAsRead(chatId: string, messageId: string, userId: string): Promise<Message> {
    // Verify user is part of this chat
    await this.chatService.getChatById(chatId, userId);

    return this.messageModel.findOneAndUpdate(
      { _id: new Types.ObjectId(messageId), chatId: new Types.ObjectId(chatId) },
      { $addToSet: { readBy: new Types.ObjectId(userId) } },
      { new: true },
    );
  }

  async deleteMessage(messageId: string, userId: string): Promise<{ message: string }> {
    const message = await this.messageModel.findOne({
      _id: new Types.ObjectId(messageId),
      sender: new Types.ObjectId(userId),
    });

    if (!message) {
      throw new NotFoundException('Message not found or you do not have permission');
    }

    message.isDeleted = true;
    message.content = 'This message was deleted';
    await message.save();

    return { message: 'Message deleted successfully' };
  }

  async getUnreadCount(chatId: string, userId: string): Promise<number> {
    return this.messageModel.countDocuments({
      chatId: new Types.ObjectId(chatId),
      sender: { $ne: new Types.ObjectId(userId) },
      readBy: { $ne: new Types.ObjectId(userId) },
      isDeleted: false,
    });
  }
}