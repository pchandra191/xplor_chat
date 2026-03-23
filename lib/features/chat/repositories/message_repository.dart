import '../models/message_model.dart';
import '../services/api_service.dart';

/// Repository for managing message data
class MessageRepository {
  final ApiService _apiService;

  MessageRepository({required ApiService apiService}) : _apiService = apiService;

  /// Get messages for a specific chat
  Future<List<Message>> getMessages(String chatId) async {
    return await _apiService.getMessages(chatId);
  }

  /// Send a message
  Future<Message> sendMessage({
    required String chatId,
    required String content,
    required String receiverId,
    bool isAiEnhanced = false,
  }) async {
    return await _apiService.sendMessage(
      chatId: chatId,
      content: content,
      receiverId: receiverId,
      isAiEnhanced: isAiEnhanced,
    );
  }

  /// Enhance message with AI (placeholder)
  Future<String> enhanceMessage(String text) async {
    return await _apiService.enhanceMessage(text);
  }
}
