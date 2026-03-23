import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';

/// Repository for managing chat data
class ChatRepository {
  final ApiService _apiService;
  final SocketService _socketService;

  ChatRepository({
    required ApiService apiService,
    required SocketService socketService,
  })  : _apiService = apiService,
        _socketService = socketService;

  /// Get all chats
  Future<List<Chat>> getChats() async {
    return await _apiService.getChats();
  }

  /// Get a specific chat by ID
  Future<Chat?> getChatById(String chatId) async {
    final chats = await _apiService.getChats();
    try {
      return chats.firstWhere((chat) => chat.id == chatId);
    } catch (_) {
      return null;
    }
  }

  /// Stream messages for real-time updates
  Stream<Message> get messageStream => _socketService.onMessage;

  /// Stream typing indicators
  Stream<Map<String, dynamic>> get typingStream => _socketService.onTyping;

  /// Stream connection status
  Stream<bool> get connectionStream => _socketService.onConnection;

  /// Stream message read events
  Stream<Map<String, dynamic>> get messageReadStream =>
      _socketService.onMessageRead;

  /// Connect to socket
  void connectSocket(String userId) {
    _socketService.connect(userId);
  }

  /// Disconnect from socket
  void disconnectSocket() {
    _socketService.disconnect();
  }

  /// Join a chat room
  void joinChat(String chatId) {
    _socketService.joinChat(chatId);
  }

  /// Leave a chat room
  void leaveChat(String chatId) {
    _socketService.leaveChat(chatId);
  }

  /// Send message via socket
  void sendMessage({
    required String chatId,
    required String content,
    required String receiverId,
    required String senderId,
    bool isAiEnhanced = false,
  }) {
    _socketService.sendMessage(
      chatId: chatId,
      content: content,
      receiverId: receiverId,
      senderId: senderId,
      isAiEnhanced: isAiEnhanced,
    );
  }

  /// Send typing indicator
  void sendTyping({
    required String chatId,
    required String senderId,
    required String receiverId,
    required bool isTyping,
  }) {
    _socketService.sendTyping(
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      isTyping: isTyping,
    );
  }

  /// Dispose resources
  void dispose() {
    _socketService.dispose();
  }
}
