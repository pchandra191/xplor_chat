import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { User } from './schemas/user.schema';
import { UpdateUserDto } from './dto/user.dto';

@Injectable()
export class UserService {
  constructor(
    @InjectModel(User.name) private userModel: Model<User>,
  ) {}

  async findById(userId: string): Promise<User> {
    const user = await this.userModel.findById(userId);
    if (!user) {
      throw new NotFoundException('User not found');
    }
    return user;
  }

  async findByPhone(phoneNumber: string): Promise<User> {
    const user = await this.userModel.findOne({ phoneNumber });
    if (!user) {
      throw new NotFoundException('User not found');
    }
    return user;
  }

  async searchUsers(query: string, currentUserId: string): Promise<User[]> {
    return this.userModel.find({
      $and: [
        { _id: { $ne: currentUserId } },
        {
          $or: [
            { username: { $regex: query, $options: 'i' } },
            { phoneNumber: { $regex: query, $options: 'i' } },
          ],
        },
      ],
    });
  }

  async updateUser(userId: string, updateUserDto: UpdateUserDto): Promise<User> {
    const user = await this.userModel.findByIdAndUpdate(
      userId,
      updateUserDto,
      { new: true },
    );
    if (!user) {
      throw new NotFoundException('User not found');
    }
    return user;
  }

  async getContacts(userId: string): Promise<User[]> {
    // In a real app, you'd have a contacts collection
    // For now, return all users except current user
    return this.userModel.find({ _id: { $ne: userId } });
  }

  async getAllUsers(): Promise<User[]> {
    return this.userModel.find();
  }
}