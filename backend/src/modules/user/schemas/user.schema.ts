import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

export type UserDocument = User & Document;

@Schema({ timestamps: true })
export class User {
  @Prop({ required: true, unique: true })
  phoneNumber: string;

  @Prop({ required: true, minlength: 3 })
  username: string;

  @Prop()
  profilePicture?: string;

  @Prop({ default: false })
  isOnline: boolean;

  @Prop()
  lastSeen: Date;

  @Prop({ type: [String], default: [] })
  blockedUsers: string[];

  @Prop({ type: [String], default: [] })
  mutedChats: string[];
}

export const UserSchema = SchemaFactory.createForClass(User);