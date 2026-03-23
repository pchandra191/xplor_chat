import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/data/models/chat_model.dart';
import '../../../core/data/providers/dummy_data_provider.dart';

/// Chat detail screen with AI send button placeholder
/// 
/// This screen is prepared for future AI integration:
/// - Text input box for composing messages
/// - Two send buttons:
///   1. Regular Send button
///   2. AI Send button (icon only, placeholder for future AI suggestions)
class ChatDetailScreen extends ConsumerStatefulWidget {
  final String chatId;

  const ChatDetailScreen({
    super.key,
    required this.chatId,
  });

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  
  // Dummy messages for display
  final List<Map<String, dynamic>> _messages = [];
  bool _showSendButton = false;

  @override
  void initState() {
    super.initState();
    // Initialize with some dummy messages
    _messages.addAll([
      {
        'message': 'Hey, how are you?',
        'isMe': false,
        'time': '10:30 AM',
      },
      {
        'message': 'I am doing great, thanks! What about you?',
        'isMe': true,
        'time': '10:32 AM',
      },
      {
        'message': 'Pretty good! Working on a new app project.',
        'isMe': false,
        'time': '10:33 AM',
      },
    ]);
    
    _messageController.addListener(() {
      final hasText = _messageController.text.isNotEmpty;
      if (hasText != _showSendButton) {
        setState(() {
          _showSendButton = hasText;
        });
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    
    setState(() {
      _messages.add({
        'message': _messageController.text,
        'isMe': true,
        'time': 'Now',
      });
    });
    
    _messageController.clear();
    
    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// TODO: Future AI Integration
  /// 
  /// This function will be connected to AI-powered message suggestions.
  /// When implemented, the AI Send button will:
  /// 1. Analyze the current message
  /// 2. Provide intelligent suggestions
  /// 3. Help users compose better responses
  /// 
  /// Implementation will include:
  /// - AI message suggestions based on conversation context
  /// - Smart reply predictions
  /// - Tone adjustment suggestions
  /// - Grammar and spelling improvements
  void _sendWithAI() {
    // Placeholder for future AI functionality
    // Currently shows a message that AI integration is coming soon
    
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI suggestions will appear here in future updates!'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    
    // Show AI feature coming soon
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('AI-powered suggestions coming soon! 🤖'),
        duration: Duration(seconds: 2),
      ),
    );
    
    // For now, just send the message normally
    _sendMessage();
  }

  void _showVideoCallDialog(BuildContext context) {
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
          '📹 Video calling feature will be available soon!\n\nThis feature requires device camera permissions.',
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

  void _showVoiceCallDialog(BuildContext context) {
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
          '📞 Voice calling feature will be available soon!',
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

  void _showAttachmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Image'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Image picker coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file),
              title: const Text('Document'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Document picker coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text('Location'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Location sharing coming soon!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showVoiceInputDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.mic, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Voice Message'),
          ],
        ),
        content: const Text(
          '🎙️ Voice recording feature will be available soon!',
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

  @override
  Widget build(BuildContext context) {
    // Get chat details based on chatId
    final chats = ref.watch(dummyChatsProvider);
    final chat = chats.firstWhere(
      (c) => c.id == widget.chatId,
      orElse: () => Chat(
        id: widget.chatId,
        name: 'Unknown',
        avatar: '',
        lastMessage: '',
        time: DateTime.now(),
        unreadCount: 0,
        isOnline: false,
      ),
    );

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        leadingWidth: 30,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 18,
              backgroundColor: colorScheme.primaryContainer,
              backgroundImage: chat.avatar.isNotEmpty ? NetworkImage(chat.avatar) : null,
              child: chat.avatar.isEmpty
                  ? Text(
                      chat.name.isNotEmpty ? chat.name[0].toUpperCase() : '?',
                      style: textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: AppConstants.paddingS),
            // Name and status
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    chat.isOnline ? 'Online' : 'Offline',
                    style: textTheme.bodySmall?.copyWith(
                      color: chat.isOnline
                          ? AppColors.statusOnline
                          : colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.videocam_outlined, color: colorScheme.onSurface),
            onPressed: () {
              _showVideoCallDialog(context);
            },
          ),
          IconButton(
            icon: Icon(Icons.call_outlined, color: colorScheme.onSurface),
            onPressed: () {
              _showVoiceCallDialog(context);
            },
          ),
        ],
      ),
      
      // Messages list
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingM,
                vertical: AppConstants.paddingS,
              ),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isMe = message['isMe'] as bool;
                return _buildMessageBubble(
                  context: context,
                  message: message['message'] as String,
                  time: message['time'] as String,
                  isMe: isMe,
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingS,
              vertical: AppConstants.paddingS,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.attach_file, color: colorScheme.onSurface.withOpacity(0.7)),
                    onPressed: () {
                      _showAttachmentOptions(context);
                    },
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingM,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _messageController,
                        focusNode: _focusNode,
                        maxLines: 4,
                        minLines: 1,
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: AppConstants.paddingS,
                          ),
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingXS),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        child: _showSendButton
                            ? Container(
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  color: colorScheme.secondaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    Icons.auto_awesome,
                                    color: colorScheme.onSecondaryContainer,
                                    size: 20,
                                  ),
                                  onPressed: _sendWithAI,
                                  tooltip: 'Send with AI Suggestions (Coming Soon)',
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        child: _showSendButton
                            ? Container(
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    Icons.send,
                                    color: colorScheme.onPrimary,
                                    size: 20,
                                  ),
                                  onPressed: _sendMessage,
                                ),
                              )
                            : IconButton(
                                icon: Icon(
                                  Icons.mic,
                                  color: colorScheme.onSurface.withOpacity(0.7),
                                ),
                                onPressed: () {
                                  _showVoiceInputDialog(context);
                                },
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({
    required BuildContext context,
    required String message,
    required String time,
    required bool isMe,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final bubbleColor = isMe ? colorScheme.primaryContainer : colorScheme.surfaceVariant;
    final textColor = isMe ? colorScheme.onPrimaryContainer : colorScheme.onSurface;
    final timeColor = isMe
        ? colorScheme.onPrimaryContainer.withOpacity(0.7)
        : colorScheme.onSurface.withOpacity(0.6);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingM,
              vertical: AppConstants.paddingS,
            ),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                bottomRight: isMe ? Radius.zero : const Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withOpacity(0.15),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 15,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    color: timeColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
