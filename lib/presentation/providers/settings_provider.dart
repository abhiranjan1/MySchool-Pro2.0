import 'package:edu_connect/core/services/notification_service.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Backs the Settings screen's "Push notifications" toggle. Persisted via
/// [NotificationService], which also gates every [NotificationService.
/// showLocal] call — so turning this off genuinely silences notifications
/// rather than just changing a cosmetic switch.
final pushNotificationsEnabledProvider =
    AsyncNotifierProvider<PushNotificationsNotifier, bool>(
      PushNotificationsNotifier.new,
    );

class PushNotificationsNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => NotificationService.instance.isEnabled();

  Future<void> setEnabled(bool enabled) async {
    state = AsyncData(enabled);
    try {
      await NotificationService.instance.setEnabled(enabled);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

/// Backs the Settings screen's "Biometric login" toggle. Persisted through
/// [AuthRepository.enableBiometric] (already wired to [AuthRepository.
/// loginBiometric] for the actual sign-in path) — see that method's doc for
/// why this gates a cached-session shortcut rather than a real OS biometric
/// prompt in demo mode.
final biometricLoginEnabledProvider =
    AsyncNotifierProvider<BiometricLoginNotifier, bool>(
      BiometricLoginNotifier.new,
    );

class BiometricLoginNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.read(authProvider.notifier).isBiometricEnabled();

  Future<void> setEnabled(bool enabled) async {
    state = AsyncData(enabled);
    try {
      await ref.read(authProvider.notifier).setBiometricEnabled(enabled);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
