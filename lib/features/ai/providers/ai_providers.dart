import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_request_model.dart';
import '../services/ai_service.dart';

/// Provider for the AI Service singleton
final aiServiceProvider = Provider<AIService>((ref) {
  return AIService();
});

/// State class for AI processing
class AIProcessingState {
  final bool isProcessing;
  final String? result;
  final String? error;

  const AIProcessingState({
    this.isProcessing = false,
    this.result,
    this.error,
  });

  AIProcessingState copyWith({
    bool? isProcessing,
    String? result,
    String? error,
  }) {
    return AIProcessingState(
      isProcessing: isProcessing ?? this.isProcessing,
      result: result ?? this.result,
      error: error ?? this.error,
    );
  }
}

/// Notifier for AI processing state
class AIProcessingNotifier extends StateNotifier<AIProcessingState> {
  final AIService _aiService;

  AIProcessingNotifier(this._aiService) : super(const AIProcessingState());

  Future<void> processRequest(AIRequest request) async {
    state = state.copyWith(isProcessing: true, error: null);
    
    try {
      final response = await _aiService.processRequest(request);
      if (response.success) {
        state = state.copyWith(isProcessing: false, result: response.result);
      } else {
        state = state.copyWith(
          isProcessing: false,
          error: response.errorMessage ?? 'Unknown error',
        );
      }
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
    }
  }

  void reset() {
    state = const AIProcessingState();
  }
}

/// Provider for AI processing state
final aiProcessingProvider =
    StateNotifierProvider<AIProcessingNotifier, AIProcessingState>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return AIProcessingNotifier(aiService);
});

/// State for smart replies
class SmartRepliesState {
  final List<String> replies;
  final bool isLoading;
  final String? error;

  const SmartRepliesState({
    this.replies = const [],
    this.isLoading = false,
    this.error,
  });

  SmartRepliesState copyWith({
    List<String>? replies,
    bool? isLoading,
    String? error,
  }) {
    return SmartRepliesState(
      replies: replies ?? this.replies,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

/// Notifier for smart replies
class SmartRepliesNotifier extends StateNotifier<SmartRepliesState> {
  final AIService _aiService;

  SmartRepliesNotifier(this._aiService) : super(const SmartRepliesState());

  Future<void> loadSmartReplies(String message) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final replies = await _aiService.getSmartReplies(message);
      state = state.copyWith(replies: replies, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clear() {
    state = const SmartRepliesState();
  }
}

/// Provider for smart replies
final smartRepliesProvider =
    StateNotifierProvider<SmartRepliesNotifier, SmartRepliesState>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return SmartRepliesNotifier(aiService);
});

/// State for conversation summary
class ConversationSummaryState {
  final String? summary;
  final bool isLoading;
  final String? error;

  const ConversationSummaryState({
    this.summary,
    this.isLoading = false,
    this.error,
  });

  ConversationSummaryState copyWith({
    String? summary,
    bool? isLoading,
    String? error,
  }) {
    return ConversationSummaryState(
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

/// Notifier for conversation summary
class ConversationSummaryNotifier extends StateNotifier<ConversationSummaryState> {
  final AIService _aiService;

  ConversationSummaryNotifier(this._aiService) : super(const ConversationSummaryState());

  Future<void> generateSummary(List<String> messages) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final summary = await _aiService.getConversationSummary(messages);
      state = state.copyWith(summary: summary, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clear() {
    state = const ConversationSummaryState();
  }
}

/// Provider for conversation summary
final conversationSummaryProvider =
    StateNotifierProvider<ConversationSummaryNotifier, ConversationSummaryState>(
        (ref) {
  final aiService = ref.watch(aiServiceProvider);
  return ConversationSummaryNotifier(aiService);
});

/// State for voice-to-text
class VoiceToTextState {
  final bool isListening;
  final String? transcribedText;
  final String? error;

  const VoiceToTextState({
    this.isListening = false,
    this.transcribedText,
    this.error,
  });

  VoiceToTextState copyWith({
    bool? isListening,
    String? transcribedText,
    String? error,
  }) {
    return VoiceToTextState(
      isListening: isListening ?? this.isListening,
      transcribedText: transcribedText ?? this.transcribedText,
      error: error ?? this.error,
    );
  }
}

/// Notifier for voice-to-text state
class VoiceToTextNotifier extends StateNotifier<VoiceToTextState> {
  VoiceToTextNotifier() : super(const VoiceToTextState());

  void startListening() {
    state = state.copyWith(isListening: true, error: null);
  }

  void stopListening() {
    state = state.copyWith(isListening: false);
  }

  void setTranscribedText(String text) {
    state = state.copyWith(transcribedText: text, isListening: false);
  }

  void setError(String error) {
    state = state.copyWith(isListening: false, error: error);
  }

  void reset() {
    state = const VoiceToTextState();
  }
}

/// Provider for voice-to-text state
final voiceToTextProvider =
    StateNotifierProvider<VoiceToTextNotifier, VoiceToTextState>((ref) {
  return VoiceToTextNotifier();
});

/// Provider for AI-enhanced message
final enhanceMessageProvider = FutureProvider.family<String, String>((ref, text) async {
  final aiService = ref.watch(aiServiceProvider);
  final request = AIRequest(
    type: AIRequestType.enhance,
    inputText: text,
  );
  final response = await aiService.processRequest(request);
  return response.result;
});

/// Provider for AI reply generation
final generateReplyProvider = FutureProvider.family<String, AIRequest>((ref, request) async {
  final aiService = ref.watch(aiServiceProvider);
  final response = await aiService.processRequest(request);
  return response.result;
});

/// Provider for grammar fixing
final fixGrammarProvider = FutureProvider.family<String, String>((ref, text) async {
  final aiService = ref.watch(aiServiceProvider);
  final request = AIRequest(
    type: AIRequestType.fixGrammar,
    inputText: text,
  );
  final response = await aiService.processRequest(request);
  return response.result;
});

/// Provider for response suggestions
final suggestResponseProvider = FutureProvider.family<List<String>, String>((ref, message) async {
  final aiService = ref.watch(aiServiceProvider);
  return await aiService.getSmartReplies(message);
});

/// Provider for image generation (placeholder)
final generateImageProvider = FutureProvider.family<String, String>((ref, prompt) async {
  final aiService = ref.watch(aiServiceProvider);
  final request = AIRequest(
    type: AIRequestType.generateImage,
    inputText: prompt,
  );
  final response = await aiService.processRequest(request);
  return response.result;
});