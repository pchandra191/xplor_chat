import { IsString, IsNotEmpty, IsOptional, IsEnum, IsMongoId } from 'class-validator';

export class SendMessageDto {
  @IsMongoId()
  @IsNotEmpty()
  chatId: string;

  @IsString()
  @IsNotEmpty()
  content: string;

  @IsEnum(['text', 'image', 'video', 'audio', 'file'])
  @IsOptional()
  type?: string;

  @IsMongoId()
  @IsOptional()
  replyTo?: string;
}