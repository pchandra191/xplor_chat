import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../models/message_model.dart';

/// Socket service for real-time communication
class SocketService {
  io.Socket? _socket;
  final String socketUrl;
  final bool useDummyMode;

  // Event listeners
  final _messageController = StreamController<Message>.broadcast();
  final _typingController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();
  final _messageReadController = StreamController<Map<String, dynamic>>.broadcast();

  SocketService({
    this.socketUrl = 'http://localhost:3000',
    this.useDummyMode = false,
  });

  // Public streams
  Stream<Message> get onMessage => _messageController.stream;
  Stream<Map<String, dynamic>> get onTyping => _typingController.stream;
  Stream<bool> get onConnection => _connectionController.stream;
  Stream<Map<String, dynamic>> get onMessageRead => _messageReadController.stream;

  bool get isConnected => _socket?.connected ?? false;

  /// Connect to the socket server
  void connect(String userId) {
    if (useDummyMode) {
      // In dummy mode, simulate connection
      _connectionController.add(true);
      return;
    }

    _socket = io.io(
      socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .enableReconnection()
          .setQuery({'userId': userId})
          .build(),
    );

    _setupEventListeners();
    _socket!.connect();
  }

  /// Disconnect from the socket server
  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _connectionController.add(false);
  }

  /// Setup socket event listeners
  void _setupEventListeners() {
    _socket!.onConnect((_) {
      _connectionController.add(true);
    });

    _socket!.onDisconnect((_) {
      _connectionController.add(false);
    });

    _socket!.onConnectError((error) {
      _connectionController.add(false);
    });

    // Listen for incoming messages
    _socket!.on('receive_message', (data) {
      final message = Message.fromJson(data as Map<String, dynamic>);
      _messageController.add(message);
    });

    // Listen for typing events
    _socket!.on('typing', (data) {
      _typingController.add(data as Map<String, dynamic>);
    });

    // Listen for message read events
    _socket!.on('message_read', (data) {
      _messageReadController.add(data as Map<String, dynamic>);
    });
  }

  /// Join a specific chat room
  void joinChat(String chatId) {
    if (useDummyMode) return;
    _socket?.emit('join_chat', chatId);
  }

  /// Leave a chat room
  void leaveChat(String chatId) {
    if (useDummyMode) return;
    _socket?.emit('leave_chat', chatId);
  }

  /// Send a message via socket
  void sendMessage({
    required String chatId,
    required String content,
    required String receiverId,
    required String senderId,
    bool isAiEnhanced = false,
  }) {
    if (useDummyMode) {
      // In dummy mode, simulate message sending
      final message = Message(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        chatId: chatId,
        senderId: senderId,
        receiverId: receiverId,
        content: content,
        timestamp: DateTime.now(),
        status: MessageStatus.sent,
        isAiEnhanced: isAiEnhanced,
      );
      _messageController.add(message);
      return;
    }

    _socket?.emit('send_message', {
      'chatId': chatId,
      'content': content,
      'receiverId': receiverId,
      'senderId': senderId,
      'isAiEnhanced': isAiEnhanced,
    });
  }

  /// Send typing indicator
  void sendTyping({
    required String chatId,
    required String senderId,
    required String receiverId,
    required bool isTyping,
  }) {
    if (useDummyMode) return;
    _socket?.emit('typing', {
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'isTyping': isTyping,
    });
  }

  /// Mark message as read
  void markAsRead({
    required String chatId,
    required String messageId,
    required String readerId,
  }) {
    if (useDummyMode) return;
    _socket?.emit('message_read', {
      'chatId': chatId,
      'messageId': messageId,
      'readerId': readerId,
    });
  }

  /// Dispose of resources
  void dispose() {
    disconnect();
    _messageController.close();
    _typingController.close();
    _connectionController.close();
    _messageReadController.close();
  }
}
