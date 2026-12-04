import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Initializes and provides access to Hive boxes used by the app.
class HiveService {
  HiveService._();

  static final HiveService instance = HiveService._();

  bool _initialized = false;

  Box<dynamic>? _userBox;
  Box<dynamic>? _settingsBox;
  Box<dynamic>? _cacheBox;

  Box<dynamic> get userBox {
    final box = _userBox;
    if (box == null || !box.isOpen) {
      throw StateError(
        'HiveService not initialized. Call HiveService.instance.init() first.',
      );
    }
    return box;
  }

  Box<dynamic> get settingsBox {
    final box = _settingsBox;
    if (box == null || !box.isOpen) {
      throw StateError(
        'HiveService not initialized. Call HiveService.instance.init() first.',
      );
    }
    return box;
  }

  Box<dynamic> get cacheBox {
    final box = _cacheBox;
    if (box == null || !box.isOpen) {
      throw StateError(
        'HiveService not initialized. Call HiveService.instance.init() first.',
      );
    }
    return box;
  }

  bool get isInitialized => _initialized;

  /// Initializes Hive and opens all required boxes.
  Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();
    await _openBoxes();
  }

  /// Initializes Hive for widget/unit tests, without using [Hive.initFlutter]
  /// (which requires the path_provider platform channel that plain
  /// `flutter test` widget tests don't provide). Pass a writable directory,
  /// e.g. one created with `Directory.systemTemp.createTempSync()`.
  Future<void> initForTesting(String storagePath) async {
    if (_initialized) return;

    Hive.init(storagePath);
    await _openBoxes();
  }

  Future<void> _openBoxes() async {
    _userBox = await Hive.openBox<dynamic>(AppConstants.hiveUserBox);
    _settingsBox = await Hive.openBox<dynamic>(AppConstants.hiveSettingsBox);
    _cacheBox = await Hive.openBox<dynamic>(AppConstants.hiveCacheBox);

    _initialized = true;
  }

  /// Closes all open boxes. Useful for testing.
  Future<void> close() async {
    await _userBox?.close();
    await _settingsBox?.close();
    await _cacheBox?.close();
    _userBox = null;
    _settingsBox = null;
    _cacheBox = null;
    _initialized = false;
  }
}
