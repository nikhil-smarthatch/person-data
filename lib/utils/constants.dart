class AppConstants {
  // App Info
  static const String appName = 'PeopleMap';
  static const String appTagline = 'Your Personal CRM';
  static const String appVersion = '1.0.0';
  
  // Database
  static const String databaseName = 'peoplemap.db';
  static const int databaseVersion = 1;
  
  // Storage
  static const String photosDirectory = 'photos';
  static const String exportsDirectory = 'exports';
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultRadius = 12.0;
  static const double avatarRadiusSmall = 20.0;
  static const double avatarRadiusMedium = 32.0;
  static const double avatarRadiusLarge = 48.0;
  static const double cardElevation = 2.0;
  
  // Animation
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration staggerAnimationDelay = Duration(milliseconds: 50);
  
  // Graph
  static const double graphNodeSize = 60.0;
  static const double graphEdgeWidth = 2.0;
  static const double graphMinZoom = 0.5;
  static const double graphMaxZoom = 3.0;
  
  // Limits
  static const int maxTags = 10;
  static const int maxCustomFields = 10;
  static const int maxGroupNameLength = 30;
  static const int maxPersonNameLength = 50;
  
  // Default Tags
  static const List<String> suggestedTags = [
    'VIP',
    'Prospect',
    'Investor',
    'Founder',
    'Designer',
    'Developer',
    'Marketing',
    'Sales',
    'Friend',
    'Family',
  ];
  
  // Contact Types
  static const List<String> contactTypes = [
    'Call',
    'Meeting',
    'Email',
    'Message',
    'Other',
  ];
  
  // Relationship Types
  static const Map<String, String> relationshipTypes = {
    'friend': 'Friend',
    'family': 'Family',
    'colleague': 'Colleague',
    'mentor': 'Mentor',
    'client': 'Client',
    'boss': 'Boss',
    'partner': 'Partner',
    'acquaintance': 'Acquaintance',
    'other': 'Other',
  };
}
