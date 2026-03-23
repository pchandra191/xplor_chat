import 'dart:math';
import '../models/ai_request_model.dart';
import 'prompts_engine.dart';

/// Centralized AI Service for processing all AI requests
/// This is a mock implementation that can be replaced with a real AI API later
class AIService {
  final Random _random = Random();

  /// Process an AI request and return the response
  /// This method acts as the main entry point for all AI operations
  Future<AIResponse> processRequest(AIRequest request) async {
    try {
      // Build the contextual prompt
      final prompt = PromptsEngine.buildPrompt(request);
      
      // Simulate API delay for realistic behavior
      await Future.delayed(Duration(milliseconds: 500 + _random.nextInt(1000)));

      // Process based on request type
      final result = await _processByType(request, prompt);

      return AIResponse(
        result: result,
        requestType: request.type,
        success: true,
      );
    } catch (e) {
      return AIResponse(
        result: 'Sorry, I encountered an error. Please try again.',
        requestType: request.type,
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Process request based on type using mock responses
  Future<String> _processByType(AIRequest request, String prompt) async {
    final input = request.inputText;
    final context = request.context;

    switch (request.type) {
      case AIRequestType.enhance:
        return _enhanceMessage(input, context);
      case AIRequestType.reply:
        return _generateReply(input, context);
      case AIRequestType.summary:
        return _generateSummary(input, context);
      case AIRequestType.fixGrammar:
        return _fixGrammar(input);
      case AIRequestType.suggestResponse:
        return _suggestResponses(input, context);
      case AIRequestType.image:
        return _analyzeImage(input);
      case AIRequestType.document:
        return _processDocument(input);
      case AIRequestType.generateImage:
        return _generateImage(input);
    }
  }

  /// Enhance/rephrase the message
  String _enhanceMessage(String input, AIContext? context) {
    final enhancements = [
      '✨ Enhanced: $input',
      'Here\'s a polished version: $input',
      'Improved: $input',
      '✨ $input (refined)',
    ];
    return enhancements[_random.nextInt(enhancements.length)];
  }

  /// Generate contextual reply
  String _generateReply(String input, AIContext? context) {
    final replies = [
      'That\'s interesting! Tell me more.',
      'I see what you mean. Let me think about that.',
      'Thanks for sharing! 😊',
      'Got it! 👍',
      'That makes sense. Let\'s discuss further.',
      'I appreciate you letting me know!',
    ];
    return replies[_random.nextInt(replies.length)];
  }

  /// Generate conversation summary
  String _generateSummary(String input, AIContext? context) {
    final summaries = [
      '📝 Summary: Key points from the conversation so far.',
      'Conversation highlights: $input',
      'Main topics discussed: ${context?.lastMessages.join(", ") ?? "General chat"}',
      'Summary: The conversation has been productive with multiple points exchanged.',
    ];
    return summaries[_random.nextInt(summaries.length)];
  }

  /// Fix grammar in text
  String _fixGrammar(String input) {
    // Simple mock grammar fix - in real implementation, use NLP API
    String fixed = input;
    
    // Capitalize first letter if not already
    if (fixed.isNotEmpty && fixed[0] != fixed[0].toUpperCase()) {
      fixed = fixed[0].toUpperCase() + fixed.substring(1);
    }
    
    // Add period at end if missing
    if (fixed.isNotEmpty && !fixed.endsWith('.') && !fixed.endsWith('!') && !fixed.endsWith('?')) {
      fixed = '$fixed.';
    }
    
    return '✨ Fixed: $fixed';
  }

  /// Suggest multiple responses
  String _suggestResponses(String input, AIContext? context) {
    final suggestions = PromptsEngine.generateSmartReplies(input);
    return suggestions.join('\n');
  }

  /// Analyze image (placeholder for future API)
  String _analyzeImage(String input) {
    return '🔍 Image Analysis (Future: AI Vision API)\n\n'
        'This is a placeholder for image analysis. '
        'In production, this would connect to an AI vision service like Google Vision or OpenAI Vision.\n\n'
        'Image context: $input';
  }

  /// Process document (placeholder for future API)
  String _processDocument(String input) {
    return '📄 Document Processing (Future: AI Document API)\n\n'
        'This is a placeholder for document processing. '
        'In production, this would connect to an AI document service.\n\n'
        'Document content: $input';
  }

  /// Generate image (placeholder for future API)
  String _generateImage(String input) {
    return '🎨 Image Generation (Future: AI Image API)\n\n'
        'This is a placeholder for image generation. '
        'In production, this would connect to services like DALL-E, Midjourney, or Stable Diffusion.\n\n'
        'Prompt: $input\n\n'
        'Generated image placeholder: [AI Generated Image]';
  }

  /// Generate smart replies for a received message
  Future<List<String>> getSmartReplies(String message) async {
    await Future.delayed(Duration(milliseconds: 300));
    return PromptsEngine.generateSmartReplies(message);
  }

  /// Get conversation summary
  Future<String> getConversationSummary(List<String> messages) async {
    final request = AIRequest(
      type: AIRequestType.summary,
      inputText: messages.join('\n'),
    );
    final response = await processRequest(request);
    return response.result;
  }
}