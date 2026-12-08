/// Global application constants used across EduConnect.
abstract final class AppConstants {
  /// Display name shown in UI, splash screens, and app metadata.
  static const String appName = 'EduConnect';

  /// Semantic version string (major.minor.patch).
  static const String appVersion = '1.0.0';

  /// Build number for release tracking.
  static const int buildNumber = 1;

  /// Combined version label for about screens.
  static const String fullVersion = '$appVersion+$buildNumber';

  // ---------------------------------------------------------------------------
  // Hive box names
  // ---------------------------------------------------------------------------

  static const String hiveUserBox = 'user_box';
  static const String hiveSettingsBox = 'settings_box';
  static const String hiveCacheBox = 'cache_box';
  static const String hiveOfflineQueueBox = 'offline_queue_box';
  static const String hiveNotificationsBox = 'notifications_box';

  // ---------------------------------------------------------------------------
  // Animation durations
  // ---------------------------------------------------------------------------

  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  static const Duration pageTransition = Duration(milliseconds: 350);
  static const Duration snackBarDuration = Duration(seconds: 3);

  // ---------------------------------------------------------------------------
  // Pagination
  // ---------------------------------------------------------------------------

  /// Default page size for list endpoints and Firestore queries.
  static const int defaultPageSize = 20;

  /// Maximum items fetched in a single batch request.
  static const int maxPageSize = 50;

  /// Threshold (from list end) at which the next page is prefetched.
  static const int paginationPrefetchThreshold = 5;

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  static const int minPasswordLength = 8;
  static const int otpLength = 6;
  static const int maxUploadSizeMb = 10;

  // ---------------------------------------------------------------------------
  // Date / time formats
  // ---------------------------------------------------------------------------

  static const String dateFormat = 'dd MMM yyyy';
  static const String dateTimeFormat = 'dd MMM yyyy, hh:mm a';
  static const String timeFormat = 'hh:mm a';

  // ---------------------------------------------------------------------------
  // Demo mode
  // ---------------------------------------------------------------------------

  /// When true, auth and data layers use in-memory mock data instead of Firebase.
  static const bool useDemoMode = false;
}
