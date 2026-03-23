import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../ai/services/ai_service.dart';
import '../../ai/providers/ai_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../providers/chat_providers.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/message_input.dart';
import '../widgets/smart_replies_chips.dart';
import '../widgets/ai_summary_banner.dart';
import '../widgets/media_picker_sheet.dart';

/// Full chat conversation screen with WhatsApp-level UI
class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;

  const ChatScreen({
    super.key,
    required this.chatId,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final String _currentUserId = 'current_user';
  List<String> _currentSmartReplies = [];
  bool _showAiSummary = false;

  @override
  void initState() {
    super.initState();
    // Join the chat room on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadChat();
      ref.read(chatRepositoryProvider).joinChat(widget.chatId);
      _loadSmartReplies();
      _generateConversationSummary();
    });
  }

  Future<void> _loadChat() async {
    final repository = ref.read(chatRepositoryProvider);
    final chat = await repository.getChatById(widget.chatId);
    if (chat != null && mounted) {
      ref.read(selectedChatProvider.notifier).state = chat;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    // Leave the chat room on dispose
    ref.read(chatRepositoryProvider).leaveChat(widget.chatId);
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _loadSmartReplies() async {
    final aiService = ref.read(aiServiceProvider);
    final replies = await aiService.getSmartReplies('Hello');
    if (mounted) {
      setState(() {
        _currentSmartReplies = replies;
      });
    }
  }

  Future<void> _generateConversationSummary() async {
    // Simulate having some conversation history
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() {
        _showAiSummary = true;
      });
    }
  }

  void _onSmartReplySelected(String reply) {
    _sendMessage(reply);
    setState(() {
      _currentSmartReplies = [];
    });
  }

  void _onAiActionResult(String result) {
    _sendAiMessage(result);
  }

  void _showMediaPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => MediaPickerSheet(
        onImageSelected: (path) {
          Navigator.pop(context);
          // Handle image selection
          _showImageAnalysisDialog(path);
        },
        onPdfSelected: (path) {
          Navigator.pop(context);
          // Handle PDF selection
          _showPdfAnalysisDialog(path);
        },
        onGenerateImage: () {
          Navigator.pop(context);
          _showImageGenerationDialog();
        },
      ),
    );
  }

  void _showImageAnalysisDialog(String path) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.image, color: Colors.amber),
            SizedBox(width: 8),
            Text('Analyze Image'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              '🔍 Image Analysis (Future: AI Vision API)\n\n'
              'This is a placeholder for image analysis. '
              'Connect to an AI vision service to analyze images.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPdfAnalysisDialog(String path) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.picture_as_pdf, color: Colors.amber),
            SizedBox(width: 8),
            Text('Analyze PDF'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.description_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              '📄 PDF Processing (Future: AI Document API)\n\n'
              'This is a placeholder for PDF analysis. '
              'Connect to an AI document service to summarize or improve documents.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showImageGenerationDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.amber),
            SizedBox(width: 8),
            Text('Generate Image'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎨 Image Generation (Future: AI Image API)\n\n'
              'This is a placeholder for image generation. '
              'Connect to DALL-E, Midjourney, or Stable Diffusion.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Enter your prompt...',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Image generation placeholder - API integration coming soon!'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
            ),
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage(String content) async {
    final chat = ref.read(selectedChatProvider);
    if (chat == null) return;

    await ref.read(messageListProvider(widget.chatId).notifier).sendMessage(
          content: content,
          receiverId: chat.participantId,
          isAiEnhanced: false,
        );

    _scrollToBottom();
  }

  Future<void> _sendAiMessage(String content) async {
    final chat = ref.read(selectedChatProvider);
    if (chat == null) return;

    await ref.read(messageListProvider(widget.chatId).notifier).sendMessage(
          content: content,
          receiverId: chat.participantId,
          isAiEnhanced: true,
        );

    _scrollToBottom();
  }

  void _startVideoCall(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.videocam, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Video Call'),
          ],
        ),
        content: const Text(
          '📹 Video calling feature will be available soon!\n\nThis feature requires device camera permissions and will be integrated with the backend for real-time communication.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _startVoiceCall(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.call, color: AppColors.online),
            SizedBox(width: 8),
            Text('Voice Call'),
          ],
        ),
        content: const Text(
          '📞 Voice calling feature will be available soon!\n\nThis feature will enable real-time voice communication with your contacts.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'ai-summary':
        setState(() => _showAiSummary = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI summary generated')),
        );
        break;
      case 'search':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.search, color: AppColors.primary),
                SizedBox(width: 8),
                Text('Search Messages'),
              ],
            ),
            content: const Text(
              '🔍 Search feature will be available soon!\n\nThis will allow you to search through all your messages in this conversation.',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        break;
      case 'clear':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.delete_outline, color: AppColors.missedCall),
                SizedBox(width: 8),
                Text('Clear Chat'),
              ],
            ),
            content: const Text(
              '🗑️ Are you sure you want to clear all messages in this chat?',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Chat cleared (feature coming soon)'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.missedCall,
                ),
                child: const Text('Clear'),
              ),
            ],
          ),
        );
        break;
      case 'block':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.block, color: AppColors.missedCall),
                SizedBox(width: 8),
                Text('Block User'),
              ],
            ),
            content: const Text(
              '🚫 Are you sure you want to block this user? You will no longer receive messages or calls from them.',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('User blocked (feature coming soon)'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.missedCall,
                ),
                child: const Text('Block'),
              ),
            ],
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(selectedChatProvider);
    final messagesAsync = ref.watch(messageListProvider(widget.chatId));
    final typingMap = ref.watch(typingProvider);
    final isTyping = typingMap[widget.chatId] ?? false;

    if (chat == null) {
      return const Scaffold(
        body: Center(
          child: Text('Chat not found'),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: _buildAppBar(chat, colorScheme),
      body: Column(
        children: [
          // AI Summary banner
          if (_showAiSummary)
            const AiSummaryBanner(),
          
          // Messages list
          Expanded(
            child: messagesAsync.when(
              data: (messages) => _buildMessageList(messages, chat, isTyping),
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AppColors.missedCall,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load messages',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    TextButton(
                      onPressed: () {
                        ref
                            .read(messageListProvider(widget.chatId).notifier)
                            .refresh();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Smart replies chips
          if (_currentSmartReplies.isNotEmpty && !isTyping)
            SmartRepliesChips(
              replies: _currentSmartReplies,
              onReplySelected: _onSmartReplySelected,
            ),

          // Message input
          MessageInput(
            onSendMessage: _sendMessage,
            onAiSend: _sendAiMessage,
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Chat chat, ColorScheme colorScheme) {
    return AppBar(
      backgroundColor: colorScheme.surface,
      elevation: 1,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).pop(),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            backgroundImage: chat.participantAvatar != null
                ? CachedNetworkImageProvider(chat.participantAvatar!)
                : null,
            child: chat.participantAvatar == null
                ? Text(
                    chat.participantName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),

          // Name and status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chat.participantName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  chat.isOnline ? 'Online' : 'Offline',
                  style: TextStyle(
                    fontSize: 12,
                    color: chat.isOnline
                        ? AppColors.online
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.videocam_outlined),
          onPressed: () => _startVideoCall(context),
        ),
        IconButton(
          icon: const Icon(Icons.call_outlined),
          onPressed: () => _startVoiceCall(context),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) => _handleMenuAction(context, value),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'ai-summary',
              child: Row(
                children: [
                  Icon(Icons.auto_awesome),
                  SizedBox(width: 12),
                  Text('Generate AI summary'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'search',
              child: Row(
                children: [
                  Icon(Icons.search),
                  SizedBox(width: 12),
                  Text('Search'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  Icon(Icons.delete_outline),
                  SizedBox(width: 12),
                  Text('Clear chat'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'block',
              child: Row(
                children: [
                  Icon(Icons.block),
                  SizedBox(width: 12),
                  Text('Block'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMessageList(List<Message> messages, Chat chat, bool isTyping) {
    return ListView.builder(
      controller: _scrollController,
      reverse: false,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: messages.length + (isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        // Show typing indicator at the bottom
        if (isTyping && index == messages.length) {
          return TypingIndicator(
            isTyping: true,
            userName: chat.participantName,
          );
        }

        final message = messages[index];
        final isCurrentUser = message.senderId == _currentUserId;

        return ChatBubble(
          message: message,
          isCurrentUser: isCurrentUser,
          onAiAction: _onAiActionResult,
        );
      },
    );
  }
}
