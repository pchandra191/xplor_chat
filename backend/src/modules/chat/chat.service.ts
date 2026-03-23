import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { Chat } from './schemas/chat.schema';
import { CreateChatDto, UpdateChatDto } from './dto/chat.dto';
import { UserService } from '../user/user.service';

@Injectable()
export class ChatService {
  constructor(
    @InjectModel(Chat.name) private chatModel: Model<Chat>,
    private userService: UserService,
  ) {}

  async createChat(createChatDto: CreateChatDto, userId: string): Promise<Chat> {
    const { participantIds, type, name, groupPicture } = createChatDto;
    
    // For direct chats, check if already exists
    if (type === 'direct' && participantIds.length === 1) {
      const existingChat = await this.chatModel.findOne({
        type: 'direct',
        participants: { $all: [new Types.ObjectId(userId), new Types.ObjectId(participantIds[0])] },
        $expr: { $eq: [{ $size: '$participants' }, 2] },
      });

      if (existingChat) {
        return existingChat;
      }
    }

    const chat = new this.chatModel({
      createdBy: new Types.ObjectId(userId),
      participants: [
        new Types.ObjectId(userId),
        ...participantIds.map((id) => new Types.ObjectId(id)),
      ],
      type: type || 'direct',
      name: type === 'group' ? name : undefined,
      groupPicture: type === 'group' ? groupPicture : undefined,
      admin: type === 'group' ? new Types.ObjectId(userId) : undefined,
      lastMessageAt: new Date(),
    });

    return await chat.save();
  }

  async getChats(userId: string): Promise<Chat[]> {
    return this.chatModel
      .find({ participants: new Types.ObjectId(userId) })
      .sort({ lastMessageAt: -1 })
      .populate('participants', 'username profilePicture isOnline')
      .populate('createdBy', 'username');
  }

  async getChatById(chatId: string, userId: string): Promise<Chat> {
    const chat = await this.chatModel.findOne({
      _id: new Types.ObjectId(chatId),
      participants: new Types.ObjectId(userId),
    }).populate('participants', 'username profilePicture isOnline phoneNumber');

    if (!chat) {
      throw new NotFoundException('Chat not found');
    }

    return chat;
  }

  async updateChat(chatId: string, userId: string, updateChatDto: UpdateChatDto): Promise<Chat> {
    const chat = await this.chatModel.findOne({
      _id: new Types.ObjectId(chatId),
      admin: new Types.ObjectId(userId),
    });

    if (!chat) {
      throw new NotFoundException('Chat not found or you are not the admin');
    }

    return await this.chatModel.findByIdAndUpdate(chatId, updateChatDto, { new: true });
  }

  async deleteChat(chatId: string, userId: string): Promise<{ message: string }> {
    const chat = await this.chatModel.findOne({
      _id: new Types.ObjectId(chatId),
      $or: [
        { createdBy: new Types.ObjectId(userId) },
        { admin: new Types.ObjectId(userId) },
      ],
    });

    if (!chat) {
      throw new NotFoundException('Chat not found or you do not have permission');
    }

    await this.chatModel.findByIdAndDelete(chatId);
    return { message: 'Chat deleted successfully' };
  }

  async addParticipant(chatId: string, userId: string, newParticipantId: string): Promise<Chat> {
    const chat = await this.chatModel.findOne({
      _id: new Types.ObjectId(chatId),
      admin: new Types.ObjectId(userId),
    });

    if (!chat) {
      throw new NotFoundException('Chat not found or you are not the admin');
    }

    return await this.chatModel.findByIdAndUpdate(
      chatId,
      { $addToSet: { participants: new Types.ObjectId(newParticipantId) } },
      { new: true },
    );
  }

  async removeParticipant(chatId: string, userId: string, participantId: string): Promise<Chat> {
    const chat = await this.chatModel.findOne({
      _id: new Types.ObjectId(chatId),
      admin: new Types.ObjectId(userId),
    });

    if (!chat) {
      throw new NotFoundException('Chat not found or you are not the admin');
    }

    return await this.chatModel.findByIdAndUpdate(
      chatId,
      { $pull: { participants: new Types.ObjectId(participantId) } },
      { new: true },
    );
  }
}