import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/premium_glass_panel.dart';
import '../../../shared/widgets/premium_page_shell.dart';
import '../../../shared/widgets/premium_section_header.dart';
import '../../../shared/widgets/search_bar_widget.dart';

/// Chat List tab showing contact groups as premium cards
class ChatListTab extends ConsumerStatefulWidget {
  const ChatListTab({super.key});

  @override
  ConsumerState<ChatListTab> createState() => _ChatListTabState();
}

class _ChatListTabState extends ConsumerState<ChatListTab> {
  final TextEditingController _searchController = TextEditingController();
  final List<_GroupCard> _groups = [
    _GroupCard(label: 'Family', avatar: 'F', isFavorite: true),
    _GroupCard(label: 'Work', avatar: 'W'),
    _GroupCard(label: 'College', avatar: 'C'),
    _GroupCard(label: 'Friends', avatar: 'FND'),
    _GroupCard(label: 'In-laws', avatar: 'I'),
  ];
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _generateAvatar(String label) {
    final initials = label.trim().split(' ').map((e) => e.isEmpty ? '' : e[0]).join();
    return initials.isEmpty ? 'G' : initials.length > 3 ? initials.substring(0, 3) : initials;
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showAISummary(BuildContext context, String label) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusXL)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI Summary for $label',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppConstants.paddingS),
              const Text(
                'AI summarizes the latest chat notes and action items for quick catch-up.',
              ),
              const SizedBox(height: AppConstants.paddingS),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleAction(BuildContext context, String value, _GroupCard group) {
    switch (value) {
      case 'favorite':
        setState(() {
          group.isFavorite = !group.isFavorite;
        });
        _showSnack(group.isFavorite ? 'Added to favorites' : 'Removed from favorites');
        break;
      case 'mute':
        setState(() {
          group.isMuted = !group.isMuted;
        });
        _showSnack(group.isMuted ? '${group.label} muted' : '${group.label} unmuted');
        break;
      case 'remove':
        setState(() {
          _groups.remove(group);
        });
        _showSnack('${group.label} removed');
        break;
      case 'edit':
        _showSnack('Editing ${group.label} (coming soon)');
        break;
      case 'ai-summary':
        _showAISummary(context, group.label);
        break;
    }
  }

  Future<void> _showCreateGroupDialog() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withOpacity(0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Want to make a new ChatList ?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: AppConstants.paddingM),
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    labelText: 'Name*',
                    labelStyle: TextStyle(color: AppColors.accentSun),
                    border: UnderlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppConstants.paddingM),
                GestureDetector(
                  onTap: () => _showSnack('Image upload placeholder'),
                  child: Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppConstants.radiusL),
                      border: Border.all(
                        color: AppColors.accentSun.withOpacity(0.6),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.image_search, size: 32, color: AppColors.accentSun),
                        SizedBox(height: AppConstants.paddingS),
                        Text(
                          'Upload Image',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.paddingM),
                ElevatedButton(
                  onPressed: () {
                    final name = controller.text.trim();
                    if (name.isEmpty) {
                      _showSnack('Please enter a name');
                      return;
                    }
                    _createGroup(name);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentSun,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingXL,
                      vertical: AppConstants.paddingM,
                    ),
                  ),
                  child: const Text('CREATE'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _createGroup(String name) {
    setState(() {
      _groups.insert(
        0,
        _GroupCard(
          label: name,
          avatar: _generateAvatar(name),
        ),
      );
    });
    _showSnack('Created "$name"');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final filtered = _groups.where((group) {
      final lower = group.label.toLowerCase();
      final query = _searchQuery.toLowerCase();
      return lower.contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PremiumPageShell(
        child: Column(
          children: [
            const SizedBox(height: AppConstants.paddingM),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
              child: PremiumSectionHeader(
                title: AppStrings.chatList,
                subtitle: 'Curated spaces & quick actions',
                icon: Icons.grid_view,
              ),
            ),
            SearchBarWidget(
              hintText: AppStrings.searchContacts,
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              onClear: () {
                setState(() {
                  _searchQuery = '';
                });
              },
            ),
            const SizedBox(height: AppConstants.paddingS),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
                child: PremiumGlassPanel(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingM / 2,
                    vertical: AppConstants.paddingS,
                  ),
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: AppConstants.paddingM,
                      mainAxisSpacing: AppConstants.paddingM,
                      childAspectRatio: 1,
                    ),
                    itemCount: filtered.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _CreateGroupCard(onTap: _showCreateGroupDialog);
                      }
                      final group = filtered[index - 1];
      return _GroupPanel(
        group: group,
        colorScheme: colorScheme,
        onAction: (value) => _handleAction(context, value, group),
      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateGroupCard extends StatelessWidget {
  const _CreateGroupCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusXL),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withOpacity(0.25),
              blurRadius: 14,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.add_circle_outline, size: 36),
              SizedBox(height: AppConstants.paddingS),
              Text(
                'Create New',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupPanel extends StatelessWidget {
  const _GroupPanel({
    required this.group,
    required this.colorScheme,
    required this.onAction,
  });

  final _GroupCard group;
  final ColorScheme colorScheme;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.18),
            offset: const Offset(0, 6),
            blurRadius: 12,
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Text(
                        group.avatar,
                        style: TextStyle(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (group.isFavorite)
                      const Icon(
                        Icons.star,
                        color: Color(0xFFFFC107),
                        size: 20,
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  group.label,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppConstants.paddingXS),
                Text(
                  group.isMuted ? 'Muted' : 'Active',
                  style: TextStyle(
                    color: group.isMuted ? colorScheme.onSurface.withOpacity(0.5) : colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 8,
            top: 8,
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.more_vert, size: 20),
              onSelected: onAction,
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'favorite',
                  child: Text(group.isFavorite ? 'Remove favorite' : 'Add to favorite'),
                ),
                PopupMenuItem(
                  value: 'mute',
                  child: Text(group.isMuted ? 'Unmute' : 'Mute'),
                ),
                const PopupMenuItem(
                  value: 'ai-summary',
                  child: Text('Generate AI Summary'),
                ),
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                const PopupMenuItem(
                  value: 'remove',
                  child: Text('Remove'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupCard {
  _GroupCard({
    required this.label,
    required this.avatar,
    this.isFavorite = false,
    this.isMuted = false,
  });

  final String label;
  final String avatar;
  bool isFavorite;
  bool isMuted;
}
