import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../ai/models/ai_request_model.dart';
import '../../ai/providers/ai_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../models/message_model.dart';

/// Chat bubble widget for displaying messages with AI actions
class ChatBubble extends ConsumerWidget {
  final Message message;
  final bool isCurrentUser;
  final bool showTime;
  final bool showStatus;
  final Function(String)? onAiAction;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    this.showTime = true,
    this.showStatus = true,
    this.onAiAction,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onLongPress: () => _showAiActionMenu(context, ref),
      // ignore: deprecated_member_use
      child: Align(
        alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          margin: EdgeInsets.only(
            left: isCurrentUser ? 48 : 8,
            right: isCurrentUser ? 8 : 48,
            top: 4,
            bottom: 4,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isCurrentUser
                ? AppColors.accentGlow
                : AppColors.surfaceVariantLight,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isCurrentUser ? 18 : 4),
              bottomRight: Radius.circular(isCurrentUser ? 4 : 18),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // AI indicator
              if (message.isAiEnhanced)
                Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 12, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'AI Enhanced',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            
            // Message content
            Text(
              message.content,
              style: TextStyle(
                color: isCurrentUser ? Colors.white : AppColors.textPrimary,
                fontSize: 15,
                height: 1.3,
              ),
            ),
            
            // Time and status
            if (showTime)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(message.timestamp),
                      style: TextStyle(
                        color: isCurrentUser
                            ? Colors.white.withOpacity(0.7)
                            : AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    if (isCurrentUser && showStatus) ...[
                      const SizedBox(width: 4),
                      _buildStatusIcon(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAiActionMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _AiActionSheet(
        message: message,
        onAction: (action, result) {
          Navigator.pop(context);
          if (onAiAction != null) {
            onAiAction!(result);
          }
        },
      ),
    );
  }

  Widget _buildStatusIcon() {
    IconData icon;
    Color color = Colors.white.withOpacity(0.7);

    switch (message.status) {
      case MessageStatus.sending:
        icon = Icons.access_time;
        break;
      case MessageStatus.sent:
        icon = Icons.check;
        break;
      case MessageStatus.delivered:
        icon = Icons.done_all;
        break;
      case MessageStatus.read:
        icon = Icons.done_all;
        color = Colors.lightBlueAccent;
        break;
      case MessageStatus.failed:
        icon = Icons.error_outline;
        color = Colors.redAccent;
        break;
    }

    return Icon(icon, size: 14, color: color);
  }

  String _formatTime(DateTime time) {
    return DateFormat('HH:mm').format(time);
  }
}

/// Bottom sheet for AI actions on message
class _AiActionSheet extends ConsumerStatefulWidget {
  final Message message;
  final Function(String, String) onAction;

  const _AiActionSheet({
    required this.message,
    required this.onAction,
  });

  @override
  ConsumerState<_AiActionSheet> createState() => _AiActionSheetState();
}

class _AiActionSheetState extends ConsumerState<_AiActionSheet> {
  bool _isProcessing = false;
  String? _processingAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Title
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.amber),
                SizedBox(width: 8),
                Text(
                  'AI Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // Message preview
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.message.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Action buttons
          if (_isProcessing)
            _buildProcessingState()
          else
            _buildActionButtons(),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildProcessingState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const CircularProgressIndicator(
            color: Colors.amber,
          ),
          const SizedBox(height: 16),
          Text(
            'Processing $_processingAction...',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _buildActionTile(
            icon: Icons.reply,
            title: 'Reply with AI',
            subtitle: 'Generate a smart reply to this message',
            onTap: () => _processAction(AIRequestType.reply, 'Generating reply...'),
          ),
          _buildActionTile(
            icon: Icons.summarize,
            title: 'Summarize',
            subtitle: 'Summarize this message',
            onTap: () => _processAction(AIRequestType.summary, 'Summarizing...'),
          ),
          _buildActionTile(
            icon: Icons.edit,
            title: 'Fix Grammar',
            subtitle: 'Correct any grammar errors',
            onTap: () => _processAction(AIRequestType.fixGrammar, 'Fixing grammar...'),
          ),
          _buildActionTile(
            icon: Icons.lightbulb_outline,
            title: 'Suggest Response',
            subtitle: 'Get AI-powered response suggestions',
            onTap: () => _processAction(AIRequestType.suggestResponse, 'Getting suggestions...'),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.amber.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.amber),
      ),
      title: Text(title),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Future<void> _processAction(AIRequestType type, String processingLabel) async {
    setState(() {
      _isProcessing = true;
      _processingAction = processingLabel;
    });

    try {
      final aiService = ref.read(aiServiceProvider);
      final request = AIRequest(
        type: type,
        inputText: widget.message.content,
      );

      final response = await aiService.processRequest(request);

      if (mounted) {
        widget.onAction(type.name, response.result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _processingAction = null;
        });
      }
    }
  }
}
