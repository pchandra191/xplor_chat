import 'package:equatable/equatable.dart';

/// Types of AI requests supported by the system
enum AIRequestType {
  /// Enhance/rephrase existing message
  enhance,
  
  /// Generate smart reply to a message
  reply,
  
  /// Summarize conversation or message
  summary,
  
  /// Analyze image content
  image,
  
  /// Process/document summarization
  document,
  
  /// Fix grammar in text
  fixGrammar,
  
  /// Generate response suggestion
  suggestResponse,
  
  /// Generate image from text prompt
  generateImage,
}

/// Context information for AI requests
class AIContext extends Equatable {
  final String senderName;
  final String receiverName;
  final List<String> lastMessages;
  final String tone;

  const AIContext({
    required this.senderName,
    required this.receiverName,
    this.lastMessages = const [],
    this.tone = 'neutral',
  });

  @override
  List<Object?> get props => [senderName, receiverName, lastMessages, tone];
}

/// AI Request model containing all necessary data for AI processing
class AIRequest extends Equatable {
  final AIRequestType type;
  final String inputText;
  final AIContext? context;
  final Map<String, dynamic>? additionalData;

  const AIRequest({
    required this.type,
    required this.inputText,
    this.context,
    this.additionalData,
  });

  @override
  List<Object?> get props => [type, inputText, context, additionalData];
}

/// AI Response model containing the processed result
class AIResponse extends Equatable {
  final String result;
  final AIRequestType requestType;
  final bool success;
  final String? errorMessage;

  const AIResponse({
    required this.result,
    required this.requestType,
    this.success = true,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [result, requestType, success, errorMessage];
}