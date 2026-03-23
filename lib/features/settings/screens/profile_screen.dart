import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_settings_notifier.dart';
import '../../../shared/widgets/premium_glass_panel.dart';
import '../../../shared/widgets/premium_page_shell.dart';

const _featureIdeas = [
  'Chat List with curated spaces',
  'Wi-Fi Call & Video Call',
  'Task assignment + word count overview',
  'Word ping + smart nudges',
  'Audio streaming & voice notes',
  'Multiple profile pictures for each chat list',
  'Reminder loop scheduler',
  'Phone verification lock for trusted contacts',
  'Global status synced with chat lists',
  'Private messaging inside groups',
  'Personalized message wishes',
  'Remote control + AI summary backdrop',
  '3D view in profile pictures',
  'Energy consumption insights',
  'Health feature (while walking notify)',
  'Collapse messages & friend radar',
  'Latency display with AI summary highlights',
];

/// Profile screen that replaces the old settings view and keeps theme controls.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(themeSettingsProvider);
    final notifier = ref.read(themeSettingsProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PremiumPageShell(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ProfileHero(colorScheme: colorScheme),
              const SizedBox(height: AppConstants.paddingM),
              _MoreAboutSection(colorScheme: colorScheme),
              const SizedBox(height: AppConstants.paddingM),
              _TopFriendsSection(colorScheme: colorScheme),
              const SizedBox(height: AppConstants.paddingM),
              _FeatureListSection(colorScheme: colorScheme),
              const SizedBox(height: AppConstants.paddingM),
              _AppearanceSection(
                settings: settings,
                notifier: notifier,
                colorScheme: colorScheme,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.colorScheme,
  });

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingL,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.35),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundImage: const NetworkImage(
              'https://images.unsplash.com/photo-1504593811423-6dd665756598?auto=format&fit=crop&w=200&q=80',
            ),
          ),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Abel Tesfaye',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                SizedBox(height: AppConstants.paddingXS),
                Text(
                  'Philosophy',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: IconButton(
              icon: const Icon(Icons.edit),
              color: colorScheme.onPrimaryContainer,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile editing coming soon')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreAboutSection extends StatelessWidget {
  const _MoreAboutSection({
    required this.colorScheme,
  });

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'More About Me',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.paddingS),
        PremiumGlassPanel(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          gradient: LinearGradient(
            colors: [
              colorScheme.surface.withOpacity(0.6),
              colorScheme.surfaceVariant.withOpacity(0.6),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: colorScheme.background,
                      borderRadius: BorderRadius.circular(AppConstants.radiusL),
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingS),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: colorScheme.background,
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppConstants.paddingM),
              Expanded(
                child: Text(
                  'Lorem ipsum is a placeholder text commonly used in the printing industry. '
                  'It keeps the focus on layout, allowing the words to feel balanced and airy.',
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.75),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopFriendsSection extends StatelessWidget {
  const _TopFriendsSection({
    required this.colorScheme,
  });

  final ColorScheme colorScheme;

  static const _friends = [
    'Rosalia',
    'Bruno',
    'Billie',
    'Rosalia',
    'Bruno',
    'Billie',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Top Friends',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.paddingS),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _friends.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppConstants.paddingS),
            itemBuilder: (context, index) {
              final name = _friends[index];
              return Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: colorScheme.surfaceVariant,
                    child: Text(
                      name[0],
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingXS),
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FeatureListSection extends StatelessWidget {
  const _FeatureListSection({
    required this.colorScheme,
  });

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return PremiumGlassPanel(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      gradient: LinearGradient(
        colors: [
          colorScheme.surface.withOpacity(0.65),
          colorScheme.surfaceVariant.withOpacity(0.65),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Feature List',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.paddingS),
          Wrap(
            spacing: AppConstants.paddingS,
            runSpacing: AppConstants.paddingS,
            children: _featureIdeas
                .map(
                  (feature) => Chip(
                    label: Text(
                      feature,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    backgroundColor: colorScheme.surfaceVariant,
                    elevation: 0,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection({
    required this.settings,
    required this.notifier,
    required this.colorScheme,
  });

  final ThemeSettings settings;
  final ThemeSettingsNotifier notifier;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    return PremiumGlassPanel(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.appearance,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.paddingS),
          Wrap(
            spacing: AppConstants.paddingS,
            children: [
              ChoiceChip(
                label: const Text(AppStrings.lightThemeLabel),
                selected: settings.manualMode == ThemeMode.light,
                onSelected: settings.autoSchedule ? null : (_) => notifier.setManualMode(ThemeMode.light),
                selectedColor: AppColors.accentPeach,
                backgroundColor: colorScheme.surfaceVariant,
                labelStyle: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              ChoiceChip(
                label: const Text(AppStrings.darkThemeLabel),
                selected: settings.manualMode == ThemeMode.dark,
                onSelected: settings.autoSchedule ? null : (_) => notifier.setManualMode(ThemeMode.dark),
                selectedColor: AppColors.accentGlow,
                backgroundColor: colorScheme.surfaceVariant,
                labelStyle: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingS),
          SwitchListTile(
            value: settings.autoSchedule,
            onChanged: notifier.toggleAutoSchedule,
            title: const Text(AppStrings.automaticTheme),
            subtitle: const Text(AppStrings.autoThemeDescription),
            activeColor: AppColors.accentGlow,
            tileColor: colorScheme.surface,
          ),
          const SizedBox(height: AppConstants.paddingS),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(AppStrings.lightStartTime),
            subtitle: Text(
              _formatTimeOfDay(context, settings.lightTime),
              style: textStyle?.copyWith(fontSize: 14),
            ),
            trailing: const Icon(Icons.schedule),
            onTap: () => _pickTime(context, settings.lightTime, notifier.updateLightTime),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(AppStrings.darkStartTime),
            subtitle: Text(
              _formatTimeOfDay(context, settings.darkTime),
              style: textStyle?.copyWith(fontSize: 14),
            ),
            trailing: const Icon(Icons.schedule),
            onTap: () => _pickTime(context, settings.darkTime, notifier.updateDarkTime),
          ),
        ],
      ),
    );
  }

  static String _formatTimeOfDay(BuildContext context, TimeOfDay time) {
    return MaterialLocalizations.of(context).formatTimeOfDay(time);
  }

  Future<void> _pickTime(
    BuildContext context,
    TimeOfDay initial,
    ValueChanged<TimeOfDay> onSelected,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.accentGlow,
                  onPrimary: AppColors.textLight,
                ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null) {
      onSelected(picked);
    }
  }
}
