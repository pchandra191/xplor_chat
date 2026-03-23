import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/data/models/call_model.dart';

/// Call tile widget for displaying a call in the list
class CallTileWidget extends StatelessWidget {
  final Call call;
  final VoidCallback onTap;

  const CallTileWidget({
    super.key,
    required this.call,
    required this.onTap,
  });

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays == 0) {
      // Today - show time
      final hour = time.hour.toString().padLeft(2, '0');
      final minute = time.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week - show day name
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[time.weekday - 1];
    } else {
      // Older - show date
      final day = time.day.toString().padLeft(2, '0');
      final month = time.month.toString().padLeft(2, '0');
      return '$day/$month';
    }
  }

  String _formatDuration(int? seconds) {
    if (seconds == null) return '';
    
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    
    if (minutes > 0) {
      return '$minutes min ${remainingSeconds}s';
    }
    return '${remainingSeconds}s';
  }

  IconData _getCallIcon() {
    switch (call.callType) {
      case CallType.missed:
        return Icons.call_missed;
      case CallType.received:
        return Icons.call_received;
      case CallType.outgoing:
        return Icons.call_made;
    }
  }

  Color _getCallIconColor(ColorScheme colorScheme) {
    switch (call.callType) {
      case CallType.missed:
        return colorScheme.error;
      case CallType.received:
        return AppColors.online;
      case CallType.outgoing:
        return colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textPrimary = colorScheme.onSurface;
    final textSecondary = colorScheme.onSurface.withOpacity(0.65);
    final avatarBackground = colorScheme.surfaceVariant;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingS,
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundImage: NetworkImage(call.avatar),
              backgroundColor: avatarBackground,
            ),
            const SizedBox(width: AppConstants.paddingM),
            
            // Call info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    call.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        _getCallIcon(),
                        size: 14,
                        color: _getCallIconColor(colorScheme),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        call.callType.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          color: _getCallIconColor(colorScheme),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (call.duration != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          _formatDuration(call.duration),
                          style: TextStyle(
                            fontSize: 12,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            
            // Time and action
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTime(call.time),
                  style: TextStyle(
                    fontSize: 12,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                IconButton(
                  icon: Icon(
                    Icons.call,
                    color: colorScheme.primary,
                    size: 20,
                  ),
                  onPressed: onTap,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
