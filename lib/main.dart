import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_settings_notifier.dart';
import 'core/router/app_router.dart';

/// XplorChat - A modern chat application with future AI integration
/// 
/// This is the main entry point of the application.
/// The app uses:
/// - Riverpod for state management
/// - GoRouter for navigation
/// - Material 3 design system
/// - Clean Architecture with feature-based structure
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  
  runApp(
    const ProviderScope(
      child: XplorChatApp(),
    ),
  );
}

/// Main application widget
class XplorChatApp extends ConsumerWidget {
  const XplorChatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeSettings = ref.watch(themeSettingsProvider);
    return MaterialApp.router(
      title: 'XplorChat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeSettings.resolveMode(DateTime.now()),
      routerConfig: AppRouter.router,
    );
  }
}
