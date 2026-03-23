import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/data/models/call_model.dart';

/// Active call screen matching the premium control layout.
class ActiveCallScreen extends StatelessWidget {
  const ActiveCallScreen({
    super.key,
    required this.call,
  });

  final Call call;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              call.avatar,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                    Colors.black.withOpacity(0.9),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingM,
                vertical: AppConstants.paddingS,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new),
                        color: AppColors.textLight,
                      ),
                      const Spacer(),
                      const Text(
                        'Wifi Call',
                        style: TextStyle(
                          color: AppColors.textLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                        color: AppColors.textLight,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.paddingL),
                  CircleAvatar(
                    radius: 64,
                    backgroundImage: NetworkImage(call.avatar),
                    backgroundColor: AppColors.surfaceLight,
                  ),
                  const SizedBox(height: AppConstants.paddingS),
                  Text(
                    call.name,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingXS),
                  Text(
                    'Connected • ${_formatCallType(call.callType)}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingM,
                      vertical: AppConstants.paddingS,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          '00:32',
                          style: TextStyle(
                            color: AppColors.textLight,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppConstants.paddingS),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _CallControl(
                              icon: Icons.volume_up,
                              label: 'Speaker',
                              onTap: () => _showSnack(context, 'Speaker toggled'),
                            ),
                            _CallControl(
                              icon: Icons.mic_off,
                              label: 'Mute',
                              onTap: () => _showSnack(context, 'Mic muted'),
                            ),
                            _CallControl(
                              icon: Icons.person_add,
                              label: 'Add',
                              onTap: () => _showSnack(context, 'Invite sent'),
                            ),
                            _CallControl(
                              icon: Icons.call_end,
                              label: 'End',
                              isDanger: true,
                              onTap: () {
                                _showSnack(context, 'Call ended');
                                Navigator.of(context).pop();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingL),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  static String _formatCallType(CallType type) {
    switch (type) {
      case CallType.missed:
        return 'Missed Call';
      case CallType.received:
        return 'Received Call';
      case CallType.outgoing:
        return 'Outgoing Call';
    }
  }
}

class _CallControl extends StatelessWidget {
  const _CallControl({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingS),
            decoration: BoxDecoration(
              color: isDanger ? AppColors.missedCall : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 24,
              color: isDanger ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: AppConstants.paddingXS),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
