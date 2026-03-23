import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import '../repositories/chat_repository.dart';
import '../repositories/message_repository.dart';

// ============ Service Providers ============

/// API Service provider
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(useDummyData: true); // Use dummy data by default
});

/// Socket Service provider
final socketServiceProvider = Provider<SocketService>((ref) {
  return SocketService(useDummyMode: true); // Use dummy mode by default
});

// ============ Repository Providers ============

/// Chat Repository provider
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(
    apiService: ref.watch(apiServiceProvider),
    socketService: ref.watch(socketServiceProvider),
  );
});

/// Message Repository provider
final messageRepositoryProvider = Provider<MessageRepository>((ref) {
  return MessageRepository(apiService: ref.watch(apiServiceProvider));
});

// ============ State Providers ============

/// Chat list state
class ChatListNotifier extends StateNotifier<AsyncValue<List<Chat>>> {
  final ChatRepository _repository;

  ChatListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadChats();
  }

  Future<void> loadChats() async {
    state = const AsyncValue.loading();
    try {
      final chats = await _repository.getChats();
      state = AsyncValue.data(chats);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    await loadChats();
  }
}

/// Chat list provider
final chatListProvider =
    StateNotifierProvider<ChatListNotifier, AsyncValue<List<Chat>>>((ref) {
  return ChatListNotifier(ref.watch(chatRepositoryProvider));
});

/// Selected chat provider
final selectedChatProvider = StateProvider<Chat?>((ref) => null);

// ============ Message Providers ============

/// Message list state for a specific chat
class MessageListNotifier extends StateNotifier<AsyncValue<List<Message>>> {
  final MessageRepository _repository;
  final ChatRepository _chatRepository;
  final String chatId;
  final String currentUserId;

  MessageListNotifier(
    this._repository,
    this._chatRepository,
    this.chatId,
    this.currentUserId,
  ) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    loadMessages();
    _listenToSocketMessages();
  }

  void _listenToSocketMessages() {
    _chatRepository.messageStream.listen((message) {
      if (message.chatId == chatId) {
        state.whenData((messages) {
          state = AsyncValue.data([...messages, message]);
        });
      }
    });
  }

  Future<void> loadMessages() async {
    state = const AsyncValue.loading();
    try {
      final messages = await _repository.getMessages(chatId);
      // Sort messages by timestamp (oldest first for display)
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      state = AsyncValue.data(messages);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> sendMessage({
    required String content,
    required String receiverId,
    bool isAiEnhanced = false,
  }) async {
    // Create optimistic message
    final optimisticMessage = Message(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      chatId: chatId,
      senderId: currentUserId,
      receiverId: receiverId,
      content: content,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
      isAiEnhanced: isAiEnhanced,
    );

    // Add to UI immediately
    state.whenData((messages) {
      state = AsyncValue.data([...messages, optimisticMessage]);
    });

    try {
      // Send via API
      final message = await _repository.sendMessage(
        chatId: chatId,
        content: content,
        receiverId: receiverId,
        isAiEnhanced: isAiEnhanced,
      );

      // Update message status
      state.whenData((messages) {
        final updatedMessages = messages.map((m) {
          if (m.id == optimisticMessage.id) {
            return message;
          }
          return m;
        }).toList();
        state = AsyncValue.data(updatedMessages);
      });
    } catch (e) {
      // Mark as failed
      state.whenData((messages) {
        final updatedMessages = messages.map((m) {
          if (m.id == optimisticMessage.id) {
            return m.copyWith(status: MessageStatus.failed);
          }
          return m;
        }).toList();
        state = AsyncValue.data(updatedMessages);
      });
    }
  }

  Future<void> refresh() async {
    await loadMessages();
  }
}

/// Message list provider (family to support multiple chats)
final messageListProvider = StateNotifierProvider.family<MessageListNotifier,
    AsyncValue<List<Message>>, String>((ref, chatId) {
  return MessageListNotifier(
    ref.watch(messageRepositoryProvider),
    ref.watch(chatRepositoryProvider),
    chatId,
    'current_user', // TODO: Get from auth
  );
});

// ============ Socket Connection Provider ============

/// Socket connection status provider
final socketConnectionProvider = StreamProvider<bool>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.connectionStream;
});

// ============ Typing Provider ============

/// Typing indicator state
class TypingNotifier extends StateNotifier<Map<String, bool>> {
  TypingNotifier() : super({});

  void setTyping(String chatId, bool isTyping) {
    state = {...state, chatId: isTyping};
  }

  bool isTyping(String chatId) {
    return state[chatId] ?? false;
  }
}

final typingProvider =
    StateNotifierProvider<TypingNotifier, Map<String, bool>>((ref) {
  return TypingNotifier();
});

// ============ AI Enhancement Provider ============

/// Enhance message with AI (placeholder function)
final enhanceMessageProvider =
    FutureProvider.family<String, String>((ref, text) async {
  final repository = ref.watch(messageRepositoryProvider);
  return await repository.enhanceMessage(text);
});
