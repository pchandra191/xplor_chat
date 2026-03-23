import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Smart replies chips widget showing AI-generated suggestions
class SmartRepliesChips extends StatelessWidget {
  final List<String> replies;
  final Function(String) onReplySelected;

  const SmartRepliesChips({
    super.key,
    required this.replies,
    required this.onReplySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, size: 16, color: Colors.amber),
                SizedBox(width: 4),
                Text(
                  'Smart Replies',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: replies.map((reply) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(
                      reply,
                      style: const TextStyle(fontSize: 13),
                    ),
                    onPressed: () => onReplySelected(reply),
                    backgroundColor: Colors.amber.withValues(alpha: 0.1),
                    side: BorderSide(color: Colors.amber.withValues(alpha: 0.3)),
                    avatar: const Icon(
                      Icons.reply,
                      size: 16,
                      color: Colors.amber,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}