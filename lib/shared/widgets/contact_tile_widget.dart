import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/data/models/contact_model.dart';

/// Contact tile widget for displaying a contact in the list
class ContactTileWidget extends StatelessWidget {
  final Contact contact;
  final VoidCallback onTap;
  final VoidCallback? onMessageTap;
  final VoidCallback? onCallTap;

  const ContactTileWidget({
    super.key,
    required this.contact,
    required this.onTap,
    this.onMessageTap,
    this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textPrimary = colorScheme.onSurface;
    final textSecondary = colorScheme.onSurface.withOpacity(0.7);
    final avatarBorder = colorScheme.surface;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingS,
        ),
        child: Row(
          children: [
            // Avatar with online indicator
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage(contact.avatar),
                  backgroundColor: avatarBorder,
                ),
                if (contact.isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surfaceLight,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppConstants.paddingM),
            
            // Contact info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.phoneNumber,
                    style: TextStyle(
                      fontSize: 14,
                      color: textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            
            // Action buttons
            if (onMessageTap != null || onCallTap != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onMessageTap != null)
                      IconButton(
                        icon: Icon(
                          Icons.message,
                          color: colorScheme.primary,
                        ),
                        onPressed: onMessageTap,
                        tooltip: 'Message',
                      ),
                      if (onCallTap != null)
                        IconButton(
                          icon: Icon(
                            Icons.call,
                            color: colorScheme.primary,
                          ),
                          onPressed: onCallTap,
                          tooltip: 'Call',
                        ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
