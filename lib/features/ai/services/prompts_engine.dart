import '../models/ai_request_model.dart';

/// Contextual prompts engine for building AI requests
/// This creates prompts based on request type and context
class PromptsEngine {
  /// Build a contextual prompt based on the AI request
  /// This modular design allows easy replacement with real API prompts
  static String buildPrompt(AIRequest request) {
    final String prompt;

    switch (request.type) {
      case AIRequestType.enhance:
        prompt = _buildEnhancePrompt(request);
        break;
      case AIRequestType.reply:
        prompt = _buildReplyPrompt(request);
        break;
      case AIRequestType.summary:
        prompt = _buildSummaryPrompt(request);
        break;
      case AIRequestType.fixGrammar:
        prompt = _buildFixGrammarPrompt(request);
        break;
      case AIRequestType.suggestResponse:
        prompt = _buildSuggestResponsePrompt(request);
        break;
      case AIRequestType.image:
        prompt = _buildImageAnalysisPrompt(request);
        break;
      case AIRequestType.document:
        prompt = _buildDocumentPrompt(request);
        break;
      case AIRequestType.generateImage:
        prompt = _buildImageGenerationPrompt(request);
        break;
    }

    return prompt;
  }

  /// Build enhance prompt - rewrite text for better clarity/grammar
  static String _buildEnhancePrompt(AIRequest request) {
    final context = request.context;
    String prompt = 'Improve the following message to make it clearer and more professional:\n\n"${request.inputText}"';
    
    if (context != null) {
      prompt += '\n\nConversation context:';
      if (context.lastMessages.isNotEmpty) {
        prompt += '\nRecent messages: ${context.lastMessages.join(" | ")}';
      }
    }
    
    return prompt;
  }

  /// Build smart reply prompt
  static String _buildReplyPrompt(AIRequest request) {
    final context = request.context;
    String prompt = 'Generate a short, contextual reply to this message:\n\n"${request.inputText}"';
    
    if (context != null) {
      prompt += '\n\nReply as ${context.receiverName} would respond.';
      prompt += '\nTone: ${context.tone}';
      if (context.lastMessages.isNotEmpty) {
        prompt += '\nPrevious conversation: ${context.lastMessages.join(" | ")}';
      }
    }
    
    return prompt;
  }

  /// Build summary prompt
  static String _buildSummaryPrompt(AIRequest request) {
    final context = request.context;
    String prompt;
    
    if (request.inputText.isNotEmpty) {
      prompt = 'Summarize the following message/conversation:\n\n${request.inputText}';
    } else if (context != null && context.lastMessages.isNotEmpty) {
      prompt = 'Summarize the key points of this conversation:\n\n${context.lastMessages.join("\n")}';
    } else {
      prompt = 'Summarize the conversation briefly.';
    }
    
    return prompt;
  }

  /// Build fix grammar prompt
  static String _buildFixGrammarPrompt(AIRequest request) {
    return 'Fix any grammar or spelling errors in this text and make it polished:\n\n"${request.inputText}"';
  }

  /// Build suggest response prompt
  static String _buildSuggestResponsePrompt(AIRequest request) {
    final context = request.context;
    String prompt = 'Suggest 3 different responses to this message:\n\n"${request.inputText}"';
    
    if (context != null) {
      prompt += '\n\nConsider the tone: ${context.tone}';
    }
    
    return prompt;
  }

  /// Build image analysis prompt (placeholder for future API)
  static String _buildImageAnalysisPrompt(AIRequest request) {
    return 'Analyze this image and provide a description (Future: connect to AI vision API)\n\nImage context: ${request.inputText}';
  }

  /// Build document processing prompt (placeholder for future API)
  static String _buildDocumentPrompt(AIRequest request) {
    return 'Process this document:\n\n${request.inputText}\n\nProvide a summary and key points.';
  }

  /// Build image generation prompt (placeholder for future API)
  static String _buildImageGenerationPrompt(AIRequest request) {
    return 'Generate an image from this description (Future: connect to AI image generation API):\n\n${request.inputText}';
  }

  /// Generate smart reply suggestions based on message content
  static List<String> generateSmartReplies(String message) {
    final lowerMessage = message.toLowerCase();
    List<String> replies = [];

    // Keyword-based reply suggestions
    if (lowerMessage.contains('hello') || lowerMessage.contains('hi') || lowerMessage.contains('hey')) {
      replies.addAll(['Hi there! 👋', 'Hey! How are you?', 'Hello! 😊']);
    }
    
    if (lowerMessage.contains('how are you') || lowerMessage.contains('how\'s it going')) {
      replies.addAll(['I\'m doing great, thanks!', 'All good, how about you?', 'Pretty well! 😄']);
    }
    
    if (lowerMessage.contains('thank') || lowerMessage.contains('thanks')) {
      replies.addAll(['You\'re welcome! 😊', 'No problem!', 'Glad I could help!']);
    }
    
    if (lowerMessage.contains('?') && !replies.isNotEmpty) {
      replies.addAll(['Let me think about that...', 'I\'ll get back to you on that.', 'That\'s a good question!']);
    }

    if (lowerMessage.contains('ok') || lowerMessage.contains('okay') || lowerMessage.contains('sure')) {
      replies.addAll(['Great! 👍', 'Perfect!', 'Sounds good!']);
    }

    // Default suggestions if no keywords matched
    if (replies.isEmpty) {
      replies.addAll([
        'Got it! 👍',
        'I understand.',
        'Let me think about that.',
      ]);
    }

    // Return first 3 suggestions
    return replies.take(3).toList();
  }
}