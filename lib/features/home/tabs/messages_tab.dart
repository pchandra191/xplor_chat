import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/data/providers/dummy_data_provider.dart';
import '../../../core/data/models/chat_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/chat_tile_widget.dart';
import '../../../shared/widgets/premium_glass_panel.dart';
import '../../../shared/widgets/premium_page_shell.dart';
import '../../../shared/widgets/search_bar_widget.dart';

/// Messages tab showing list of chat conversations
class MessagesTab extends ConsumerStatefulWidget {
  const MessagesTab({super.key});

  @override
  ConsumerState<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends ConsumerState<MessagesTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chats = ref.watch(dummyChatsProvider);
    final filteredChats = _searchQuery.isEmpty
        ? chats
        : chats.where((chat) {
            final name = chat.name.toLowerCase();
            final message = chat.lastMessage.toLowerCase();
            final query = _searchQuery.toLowerCase();
            return name.contains(query) || message.contains(query);
          }).toList();
    final recents = filteredChats.take(5).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNewChatDialog(context),
        child: const Icon(Icons.edit),
      ),
      body: PremiumPageShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppConstants.paddingM),
            _MessagesHeroHeader(
              onProfileTap: () => context.push('/home/settings'),
            ),
            const SizedBox(height: AppConstants.paddingM / 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
              child: SearchBarWidget(
                hintText: AppStrings.searchChats,
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                onClear: () => setState(() => _searchQuery = ''),
              ),
            ),
            const SizedBox(height: AppConstants.paddingM / 2),
            _RecentsStrip(
              recents: recents,
              onCreateNew: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Create station coming soon')),
              ),
              onAvatarTap: (chat) => context.push('/home/chat/${chat.id}'),
            ),
            const SizedBox(height: AppConstants.paddingM),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
                child: PremiumGlassPanel(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingM / 2,
                    vertical: AppConstants.paddingS,
                  ),
                  borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                  child: filteredChats.isEmpty
                      ? const _PremiumEmptyState()
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: filteredChats.length,
                          separatorBuilder: (_, __) => const SizedBox(height: AppConstants.paddingS / 2),
                          itemBuilder: (context, index) {
                            final chat = filteredChats[index];
                            return ChatTileWidget(
                              chat: chat,
                              onTap: () => context.push('/home/chat/${chat.id}'),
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

  Future<void> _showNewChatDialog(BuildContext context) async {
    final contacts = ref.read(dummyContactsProvider);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.85,
          minChildSize: 0.4,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppConstants.paddingM),
                  Container(
                    width: 48,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingM,
                      vertical: AppConstants.paddingM / 2,
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Start new chat',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: contacts.isEmpty
                        ? const Center(child: Text('No contacts available'))
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            controller: scrollController,
                            itemCount: contacts.length,
                            itemBuilder: (context, index) {
                              final contact = contacts[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: contact.avatar.isNotEmpty
                                      ? NetworkImage(contact.avatar)
                                      : null,
                                  child: contact.avatar.isEmpty
                                      ? Text(contact.name[0].toUpperCase())
                                      : null,
                                ),
                                title: Text(contact.name),
                                subtitle: Text(contact.phoneNumber),
                                trailing: contact.isOnline
                                    ? const Icon(Icons.circle, size: 10, color: AppColors.online)
                                    : null,
                                onTap: () {
                                  Navigator.pop(context);
                                  context.push('/home/chat/${contact.id}');
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _MessagesHeroHeader extends StatelessWidget {
  const _MessagesHeroHeader({
    required this.onProfileTap,
  });

  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withOpacity(0.9),
                  colorScheme.primaryContainer.withOpacity(0.85),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withOpacity(0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Hello',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    SizedBox(height: AppConstants.paddingXS),
                    Text(
                      'Start a conversation',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: AppConstants.paddingM),
                    Text(
                      'Premium feel • Inspired by WhatsApp',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onProfileTap,
                  child: CircleAvatar(
                    radius: 32,
                    backgroundImage: const NetworkImage(
                      'https://images.unsplash.com/photo-1504593811423-6dd665756598?auto=format&fit=crop&w=200&q=80',
                    ),
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            top: 16,
            child: IconButton(
              onPressed: onProfileTap,
              icon: const Icon(Icons.settings),
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentsStrip extends StatelessWidget {
  const _RecentsStrip({
    required this.recents,
    required this.onCreateNew,
    required this.onAvatarTap,
  });

  final List<Chat> recents;
  final VoidCallback onCreateNew;
  final ValueChanged<Chat> onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 118,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recents',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppConstants.paddingS),
            Expanded(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recents.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: AppConstants.paddingM),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Column(
                      children: [
                        GestureDetector(
                          onTap: onCreateNew,
                          child: Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.shadow.withOpacity(0.25),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.add, color: AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: AppConstants.paddingXS),
                        const Text(
                          'Your Station',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    );
                  }
                  final chat = recents[index - 1];
                  return GestureDetector(
                    onTap: () => onAvatarTap(chat),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundImage: NetworkImage(chat.avatar),
                          backgroundColor: colorScheme.surfaceVariant,
                        ),
                        const SizedBox(height: AppConstants.paddingXS),
                        Text(
                          chat.name.split(' ').first,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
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
}

class _PremiumEmptyState extends StatelessWidget {
  const _PremiumEmptyState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.accentGlow, AppColors.accentPeach],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.chat_bubble_outline,
              color: AppColors.textLight,
              size: 42,
            ),
          ),
          const SizedBox(height: AppConstants.paddingL),
          Text(
            AppStrings.noConversation,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppConstants.paddingXS),
          Text(
            AppStrings.startAConversation,
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurface.withOpacity(0.65),
            ),
          ),
          const SizedBox(height: AppConstants.paddingM),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentSun,
              foregroundColor: AppColors.textLight,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingXL,
                vertical: AppConstants.paddingM,
              ),
            ),
            child: const Text('Start Chatting'),
          ),
        ],
      ),
    );
  }
}
