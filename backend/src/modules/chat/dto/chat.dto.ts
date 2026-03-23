import { IsString, IsArray, IsOptional, IsEnum, IsMongoId } from 'class-validator';

export class CreateChatDto {
  @IsArray()
  @IsMongoId({ each: true })
  participantIds: string[];

  @IsEnum(['direct', 'group'])
  @IsOptional()
  type?: string;

  @IsString()
  @IsOptional()
  name?: string;

  @IsString()
  @IsOptional()
  groupPicture?: string;
}

export class UpdateChatDto {
  @IsString()
  @IsOptional()
  name?: string;

  @IsString()
  @IsOptional()
  groupPicture?: string;
}