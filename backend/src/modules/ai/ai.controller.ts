import { Controller, Post, Body, UseGuards, Request } from '@nestjs/common';
import { AiService } from './ai.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@Controller('api/ai')
@UseGuards(JwtAuthGuard)
export class AiController {
  constructor(private aiService: AiService) {}

  @Post('suggestions')
  async generateSuggestion(
    @Body() body: { context: string },
    @Request() req,
  ) {
    return this.aiService.generateMessageSuggestion(req.user.userId, body.context);
  }

  @Post('reply-options')
  async getReplyOptions(@Body() body: { messageId: string }) {
    return this.aiService.generateReplyOptions(body.messageId);
  }

  @Post('sentiment')
  async analyzeSentiment(@Body() body: { content: string }) {
    return this.aiService.analyzeMessageSentiment(body.content);
  }

  @Post('summary')
  async getChatSummary(@Body() body: { chatId: string }) {
    return this.aiService.getChatSummary(body.chatId);
  }
}