import 'package:dio/dio.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

/// API Service for chat operations using Dio
class ApiService {
  late final Dio _dio;
  final String baseUrl;
  final bool useDummyData;

  ApiService({
    this.baseUrl = 'http://localhost:3000/api',
    this.useDummyData = false,
  }) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // Add interceptors for logging and error handling
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Add auth token if available
        // options.headers['Authorization'] = 'Bearer $token';
        return handler.next(options);
      },
      onError: (error, handler) {
        // Handle errors globally
        return handler.next(error);
      },
    ));
  }

  /// Get list of chats
  Future<List<Chat>> getChats() async {
    if (useDummyData) {
      return _getDummyChats();
    }

    try {
      final response = await _dio.get('/chats');
      final List<dynamic> data = response.data;
      return data.map((json) => Chat.fromJson(json)).toList();
    } catch (e) {
      // Fallback to dummy data on error
      return _getDummyChats();
    }
  }

  /// Get messages for a specific chat
  Future<List<Message>> getMessages(String chatId) async {
    if (useDummyData) {
      return _getDummyMessages(chatId);
    }

    try {
      final response = await _dio.get('/messages/$chatId');
      final List<dynamic> data = response.data;
      return data.map((json) => Message.fromJson(json)).toList();
    } catch (e) {
      // Fallback to dummy data on error
      return _getDummyMessages(chatId);
    }
  }

  /// Send a message
  Future<Message> sendMessage({
    required String chatId,
    required String content,
    required String receiverId,
    bool isAiEnhanced = false,
  }) async {
    if (useDummyData) {
      return _createDummyMessage(chatId, content, receiverId, isAiEnhanced);
    }

    try {
      final response = await _dio.post('/messages', data: {
        'chatId': chatId,
        'content': content,
        'receiverId': receiverId,
        'isAiEnhanced': isAiEnhanced,
      });
      return Message.fromJson(response.data);
    } catch (e) {
      // Fallback to dummy message on error
      return _createDummyMessage(chatId, content, receiverId, isAiEnhanced);
    }
  }

  /// Enhance message with AI (placeholder)
  Future<String> enhanceMessage(String text) async {
    // TODO: Implement actual AI API call
    // For now, return enhanced text as placeholder
    await Future.delayed(const Duration(milliseconds: 500));
    return '✨ $text';
  }

  // ============ Dummy Data Methods ============

  List<Chat> _getDummyChats() {
    final now = DateTime.now();
    return [
      Chat(
        id: '1',
        participantId: 'user_1',
        participantName: 'Alex Johnson',
        participantAvatar: 'https://i.pravatar.cc/150?img=1',
        lastMessage: 'Hey! How are you?',
        lastMessageTime: now.subtract(const Duration(minutes: 5)),
        unreadCount: 2,
        isOnline: true,
      ),
      Chat(
        id: '2',
        participantId: 'user_2',
        participantName: 'Sarah Williams',
        participantAvatar: 'https://i.pravatar.cc/150?img=5',
        lastMessage: 'See you tomorrow!',
        lastMessageTime: now.subtract(const Duration(hours: 1)),
        unreadCount: 0,
        isOnline: false,
      ),
      Chat(
        id: '3',
        participantId: 'user_3',
        participantName: 'Mike Brown',
        participantAvatar: 'https://i.pravatar.cc/150?img=8',
        lastMessage: 'Thanks for the help 🙏',
        lastMessageTime: now.subtract(const Duration(hours: 3)),
        unreadCount: 0,
        isOnline: true,
      ),
      Chat(
        id: '4',
        participantId: 'user_4',
        participantName: 'Emily Davis',
        participantAvatar: 'https://i.pravatar.cc/150?img=9',
        lastMessage: 'Let me know when you\'re free',
        lastMessageTime: now.subtract(const Duration(days: 1)),
        unreadCount: 1,
        isOnline: false,
      ),
    ];
  }

  List<Message> _getDummyMessages(String chatId) {
    final now = DateTime.now();
    final currentUserId = 'current_user';
    final otherUserId = chatId == '1' ? 'user_1' : chatId == '2' ? 'user_2' : chatId == '3' ? 'user_3' : 'user_4';

    return [
      Message(
        id: 'msg_1',
        chatId: chatId,
        senderId: otherUserId,
        receiverId: currentUserId,
        content: 'Hey there! 👋',
        timestamp: now.subtract(const Duration(hours: 2)),
        status: MessageStatus.read,
      ),
      Message(
        id: 'msg_2',
        chatId: chatId,
        senderId: currentUserId,
        receiverId: otherUserId,
        content: 'Hi! How\'s it going?',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 55)),
        status: MessageStatus.read,
      ),
      Message(
        id: 'msg_3',
        chatId: chatId,
        senderId: otherUserId,
        receiverId: currentUserId,
        content: 'Pretty good! Working on a new project',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 30)),
        status: MessageStatus.read,
      ),
      Message(
        id: 'msg_4',
        chatId: chatId,
        senderId: currentUserId,
        receiverId: otherUserId,
        content: 'That sounds interesting! What kind of project?',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 15)),
        status: MessageStatus.read,
      ),
      Message(
        id: 'msg_5',
        chatId: chatId,
        senderId: otherUserId,
        receiverId: currentUserId,
        content: 'It\'s a chat application with AI integration!',
        timestamp: now.subtract(const Duration(minutes: 30)),
        status: MessageStatus.delivered,
      ),
      Message(
        id: 'msg_6',
        chatId: chatId,
        senderId: otherUserId,
        receiverId: currentUserId,
        content: 'Hey! How are you?',
        timestamp: now.subtract(const Duration(minutes: 5)),
        status: MessageStatus.sent,
      ),
    ];
  }

  Message _createDummyMessage(
    String chatId,
    String content,
    String receiverId,
    bool isAiEnhanced,
  ) {
    final currentUserId = 'current_user';
    return Message(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: chatId,
      senderId: currentUserId,
      receiverId: receiverId,
      content: content,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
      isAiEnhanced: isAiEnhanced,
    );
  }
}
