import { Controller, Get, Put, Param, Body, Query, UseGuards, Request } from '@nestjs/common';
import { UserService } from './user.service';
import { UpdateUserDto } from './dto/user.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@Controller('api/users')
export class UserController {
  constructor(private userService: UserService) {}

  @Get('me')
  @UseGuards(JwtAuthGuard)
  async getCurrentUser(@Request() req) {
    const user = await this.userService.findById(req.user.userId);
    return {
      id: user._id,
      phoneNumber: user.phoneNumber,
      username: user.username,
      profilePicture: user.profilePicture,
      isOnline: user.isOnline,
      lastSeen: user.lastSeen,
    };
  }

  @Get(':id')
  @UseGuards(JwtAuthGuard)
  async getUserById(@Param('id') id: string) {
    const user = await this.userService.findById(id);
    return {
      id: user._id,
      phoneNumber: user.phoneNumber,
      username: user.username,
      profilePicture: user.profilePicture,
      isOnline: user.isOnline,
      lastSeen: user.lastSeen,
    };
  }

  @Put('me')
  @UseGuards(JwtAuthGuard)
  async updateCurrentUser(
    @Request() req,
    @Body() updateUserDto: UpdateUserDto,
  ) {
    const user = await this.userService.updateUser(req.user.userId, updateUserDto);
    return {
      id: user._id,
      phoneNumber: user.phoneNumber,
      username: user.username,
      profilePicture: user.profilePicture,
      isOnline: user.isOnline,
    };
  }

  @Get('search/:query')
  @UseGuards(JwtAuthGuard)
  async searchUsers(@Param('query') query: string, @Request() req) {
    const users = await this.userService.searchUsers(query, req.user.userId);
    return users.map((user) => ({
      id: user._id,
      phoneNumber: user.phoneNumber,
      username: user.username,
      profilePicture: user.profilePicture,
      isOnline: user.isOnline,
    }));
  }

  @Get('contacts/list')
  @UseGuards(JwtAuthGuard)
  async getContacts(@Request() req) {
    const users = await this.userService.getContacts(req.user.userId);
    return users.map((user) => ({
      id: user._id,
      phoneNumber: user.phoneNumber,
      username: user.username,
      profilePicture: user.profilePicture,
      isOnline: user.isOnline,
      lastSeen: user.lastSeen,
    }));
  }
}