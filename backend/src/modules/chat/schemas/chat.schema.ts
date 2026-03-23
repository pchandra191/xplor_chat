import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type ChatDocument = Chat & Document;

@Schema({ timestamps: true })
export class Chat {
  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  createdBy: Types.ObjectId;

  @Prop({ type: [{ type: Types.ObjectId, ref: 'User' }], required: true })
  participants: Types.ObjectId[];

  @Prop({ type: String, enum: ['direct', 'group'], default: 'direct' })
  type: string;

  @Prop()
  name?: string; // For group chats

  @Prop()
  groupPicture?: string;

  @Prop({ type: Types.ObjectId, ref: 'User' })
  admin: Types.ObjectId;

  @Prop({ default: false })
  isMuted: boolean;

  @Prop({ type: Date })
  lastMessageAt: Date;
}

export const ChatSchema = SchemaFactory.createForClass(Chat);