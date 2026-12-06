import 'package:edu_connect/presentation/providers/locale_provider.dart';
import 'package:edu_connect/presentation/providers/settings_provider.dart';
import 'package:edu_connect/presentation/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final pushNotifications = ref.watch(pushNotificationsEnabledProvider);
    final biometricLogin = ref.watch(biometricLoginEnabledProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(
              value: ThemeMode.light,
              label: Text('Light'),
              icon: Icon(Icons.light_mode),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              label: Text('Dark'),
              icon: Icon(Icons.dark_mode),
            ),
            ButtonSegment(
              value: ThemeMode.system,
              label: Text('System'),
              icon: Icon(Icons.settings_brightness),
            ),
          ],
          selected: {themeMode},
          onSelectionChanged: (s) =>
              ref.read(themeModeProvider.notifier).setThemeMode(s.first),
        ),
        const SizedBox(height: 24),
        Text('Language', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'en', label: Text('English')),
            ButtonSegment(value: 'hi', label: Text('हिंदी')),
          ],
          selected: {locale.languageCode},
          onSelectionChanged: (s) =>
              ref.read(localeProvider.notifier).setLocale(s.first),
        ),
        const SizedBox(height: 24),
        SwitchListTile(
          title: const Text('Push notifications'),
          subtitle: const Text('Receive alerts for notices and fees'),
          value: pushNotifications.valueOrNull ?? true,
          onChanged: pushNotifications.isLoading
              ? null
              : (value) => ref
                    .read(pushNotificationsEnabledProvider.notifier)
                    .setEnabled(value),
        ),
        SwitchListTile(
          title: const Text('Biometric login'),
          subtitle: const Text('Use fingerprint or face unlock'),
          value: biometricLogin.valueOrNull ?? false,
          onChanged: biometricLogin.isLoading
              ? null
              : (value) => ref
                    .read(biometricLoginEnabledProvider.notifier)
                    .setEnabled(value),
        ),
      ],
    );
  }
}
