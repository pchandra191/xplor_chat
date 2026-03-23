/// App-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'XplorChat';
  static const String appTagline = 'Connect with AI-powered messaging';

  // Route Names
  static const String splash = '/';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String home = '/home';
  static const String messages = '/home/messages';
  static const String chatList = '/home/chat-list';
  static const String calls = '/home/calls';
  static const String chatDetail = '/chat/:chatId';

  // Default Values
  static const String defaultCountryCode = '+91';
  static const int otpLength = 6;
  static const int maxMessageLength = 1000;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Padding & Margins
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  // Border Radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusCircle = 100.0;

  // Icon Sizes
  static const double iconS = 16.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;
}

/// String constants for UI text
class AppStrings {
  AppStrings._();

  // Auth
  static const String welcome = 'Welcome to XplorChat';
  static const String enterMobileNumber = 'Enter your mobile number';
  static const String continueBtn = 'Continue';
  static const String verifyOtp = 'Verify OTP';
  static const String enterOtp = 'Enter the 6-digit code sent to';
  static const String resendOtp = 'Resend OTP';
  static const String otpSent = 'OTP sent successfully';

  // Navigation
  static const String messages = 'Messages';
  static const String chatList = 'Chat List';
  static const String calls = 'Calls';
  static const String settings = 'Settings';

  // Chat
  static const String typeMessage = 'Type a message...';
  static const String send = 'Send';
  static const String aiSend = 'AI Send';
  static const String newChat = 'New Chat';
  static const String createGroup = 'Create Group';
  static const String search = 'Search';
  static const String searchChats = 'Search chats...';
  static const String searchContacts = 'Search contacts...';
  static const String searchCalls = 'Search calls...';
  static const String noChats = 'No chats yet';
  static const String noContacts = 'No contacts yet';
  static const String noCalls = 'No calls yet';

  // Actions
  static const String call = 'Call';
  static const String videoCall = 'Video Call';
  static const String delete = 'Delete';
  static const String mute = 'Mute';
  static const String archive = 'Archive';

  // Future AI Integration
  static const String aiSuggestionPlaceholder = 'AI will suggest message responses here';
  static const String aiFeatureComingSoon = 'AI-powered messaging coming soon!';

  // Premium copy
  static const String noConversation = 'No Conversation';
  static const String startAConversation = 'Start a conversation';
  static const String premiumGreeting = 'Hello';

  // Appearance / theming
  static const String appearance = 'Appearance';
  static const String themeMode = 'Theme Mode';
  static const String automaticTheme = 'Automatic Theme';
  static const String autoThemeDescription = 'Automatically switch between light and dark themes';
  static const String lightThemeLabel = 'Light';
  static const String darkThemeLabel = 'Dark';
  static const String lightStartTime = 'Light theme starts';
  static const String darkStartTime = 'Dark theme starts';
}
