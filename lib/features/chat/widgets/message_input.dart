import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../ai/models/ai_request_model.dart';
import '../../ai/providers/ai_providers.dart';
import '../../../core/theme/app_theme.dart';

/// Message input widget with regular and AI send buttons
class MessageInput extends StatefulWidget {
  final Function(String) onSendMessage;
  final Function(String) onAiSend;
  final bool isLoading;

  const MessageInput({
    super.key,
    required this.onSendMessage,
    required this.onAiSend,
    this.isLoading = false,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;
  String? _pendingAiMessage;
  bool _isVoiceListening = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = _controller.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    widget.onSendMessage(text);
    _controller.clear();
  }

  void _sendAiMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // Show dialog to confirm AI enhancement
    _showAiEnhanceDialog(text);
  }

  void _handleVoiceInput() async {
    if (_isVoiceListening) {
      // Stop listening
      setState(() {
        _isVoiceListening = false;
      });
    } else {
      // Start listening
      setState(() {
        _isVoiceListening = true;
      });
      
      // Simulate voice input (in real app, use speech_to_text package)
      await Future.delayed(const Duration(seconds: 2));
      
      // For demo, simulate some transcribed text
      final transcribedText = 'Hey, how are you doing today?';
      
      setState(() {
        _isVoiceListening = false;
        _controller.text = transcribedText;
        _hasText = true;
      });
    }
  }

  final ImagePicker _imagePicker = ImagePicker();

  void _showAiEnhanceDialog(String originalText) {
    showDialog(
      context: context,
      builder: (context) => _AiEnhanceDialog(
        originalText: originalText,
        onConfirm: (enhancedText) {
          widget.onAiSend(enhancedText);
          _controller.clear();
        },
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: source);
      if (image != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image selected: ${image.name}')),
        );
        // TODO: Send image to chat
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  void _showAttachmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primary),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file, color: AppColors.primary),
              title: const Text('Document'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Document picker coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on, color: AppColors.primary),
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

  void _showEmojiPicker(BuildContext context) {
    // Simple emoji categories
    final List<String> _commonEmojis = [
      '😀', '😃', '😄', '😁', '😆', '😅', '🤣', '😂',
      '🙂', '🙃', '😉', '😊', '😇', '🥰', '😍', '🤩',
      '😘', '😗', '😚', '😙', '🥲', '😋', '😛', '😜',
      '🤪', '😝', '🤑', '🤗', '🤭', '🤫', '🤔', '🤐',
      '🤨', '😐', '😑', '😶', '😏', '😒', '🙄', '😬',
      '🤥', '😌', '😔', '😪', '🤤', '😴', '😷', '🤒',
      '❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍',
      '👍', '👎', '👏', '🙌', '🤝', '🙏', '💪', '🤘',
      '❤️', '🔥', '✨', '⭐', '🌟', '💫', '💥', '💯',
      '🎉', '🎊', '🎁', '🏆', '🥇', '🎯', '🎮', '🎲',
    ];

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => Container(
        height: 300,
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  const Text(
                    'Emoji Keyboard',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemCount: _commonEmojis.length,
                itemBuilder: (context, index) {
                  final emoji = _commonEmojis[index];
                  return InkWell(
                    onTap: () {
                      _controller.text = _controller.text + emoji;
                      _controller.selection = TextSelection.fromPosition(
                        TextPosition(offset: _controller.text.length),
                      );
                    },
                    child: Center(
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Attachment button
            _buildIconButton(
              icon: Icons.attach_file,
              onPressed: () => _showAttachmentOptions(context),
            ),

            // Text input
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 120),
                decoration: BoxDecoration(
                  color: AppColors.inputBackground,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Message...',
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary.withOpacity(0.6),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),

            const SizedBox(width: 4),

            // Emoji button
            _buildIconButton(
              icon: Icons.emoji_emotions_outlined,
              onPressed: () => _showEmojiPicker(context),
            ),

            // Send button or loading
            if (widget.isLoading)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                ),
              )
            else if (_hasText) ...[
              // AI Send button (✨)
              _buildSendButton(
                icon: Icons.auto_awesome,
                color: Colors.amber,
                onPressed: _sendAiMessage,
                tooltip: 'Enhance with AI',
              ),
              const SizedBox(width: 4),
              // Regular Send button
              _buildSendButton(
                icon: Icons.send,
                color: AppColors.accentGlow,
                onPressed: _sendMessage,
                tooltip: 'Send message',
              ),
            ]
            else
              _buildVoiceButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(icon, color: AppColors.textSecondary),
      onPressed: onPressed,
    );
  }

  Widget _buildSendButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onPressed,
        tooltip: tooltip,
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(),
      ),
    );
  }

  Widget _buildVoiceButton() {
    return Container(
      decoration: BoxDecoration(
        color: _isVoiceListening ? AppColors.missedCall : AppColors.textSecondary,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(
          _isVoiceListening ? Icons.stop : Icons.mic,
          color: Colors.white,
          size: 20,
        ),
        onPressed: _handleVoiceInput,
        tooltip: _isVoiceListening ? 'Stop recording' : 'Voice input',
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(),
      ),
    );
  }
}

/// AI enhancement dialog
class _AiEnhanceDialog extends ConsumerStatefulWidget {
  final String originalText;
  final Function(String) onConfirm;

  const _AiEnhanceDialog({
    required this.originalText,
    required this.onConfirm,
  });

  @override
  ConsumerState<_AiEnhanceDialog> createState() => _AiEnhanceDialogState();
}

class _AiEnhanceDialogState extends ConsumerState<_AiEnhanceDialog> {
  String? _enhancedText;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _enhanceMessage();
  }

  Future<void> _enhanceMessage() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final aiService = ref.read(aiServiceProvider);
      final request = AIRequest(
        type: AIRequestType.enhance,
        inputText: widget.originalText,
      );
      
      final response = await aiService.processRequest(request);
      
      setState(() {
        _enhancedText = response.result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _enhancedText = '✨ ${widget.originalText}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.auto_awesome, color: Colors.amber),
          SizedBox(width: 8),
          Text('AI Enhanced Message'),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: _isLoading
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Enhancing your message...'),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Original:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.inputBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(widget.originalText),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Enhanced:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: Text(
                      _enhancedText ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (!_isLoading)
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onConfirm(_enhancedText!);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
            ),
            child: const Text('Send Enhanced'),
          ),
      ],
    );
  }
}
