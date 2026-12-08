import 'package:flutter/material.dart';

/// App-wide "something is happening" indicator.
///
/// Lots of actions in this app — resetting a password, enabling/disabling a
/// login, creating a student/teacher/parent/staff account, asking the
/// homework helper, verifying a payment — go through a Cloud Function and
/// take a real network round trip. Without this, tapping the button looked
/// like nothing happened until the result (or an error) suddenly appeared.
///
/// Call [GlobalLoader.run] around any such `Future` and a translucent
/// full-screen spinner appears for its whole duration, so the person can
/// always tell an operation is in progress. A counter supports several
/// overlapping operations; the overlay only disappears once every one of
/// them has finished (including when one throws — the overlay still comes
/// back down).
class GlobalLoader {
  GlobalLoader._();

  static final ValueNotifier<int> activeCount = ValueNotifier<int>(0);
  static final ValueNotifier<String?> message = ValueNotifier<String?>(null);

  /// Shows the overlay (or keeps it showing, for a nested/overlapping call).
  static void show({String? message}) {
    if (message != null) GlobalLoader.message.value = message;
    activeCount.value++;
  }

  /// Hides one "layer" of the overlay; it only actually disappears once
  /// every outstanding [show] has a matching [hide].
  static void hide() {
    if (activeCount.value > 0) {
      activeCount.value--;
    }
    if (activeCount.value == 0) {
      message.value = null;
    }
  }

  /// Runs [action] with the overlay shown for its whole duration. Rethrows
  /// whatever [action] throws, after making sure the overlay comes back
  /// down first.
  static Future<T> run<T>(
    Future<T> Function() action, {
    String? message,
  }) async {
    show(message: message);
    try {
      return await action();
    } finally {
      hide();
    }
  }
}

/// Mount once near the root of the app (see `lib/app.dart`'s
/// `MaterialApp.router(builder: ...)`). Renders [child] plus, on top of it,
/// a translucent full-screen spinner whenever [GlobalLoader] reports an
/// operation in progress anywhere in the app.
class GlobalLoaderOverlay extends StatelessWidget {
  const GlobalLoaderOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        ValueListenableBuilder<int>(
          valueListenable: GlobalLoader.activeCount,
          builder: (context, count, _) {
            if (count == 0) return const SizedBox.shrink();
            return Positioned.fill(
              child: AbsorbPointer(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.35),
                  child: Center(
                    child: ValueListenableBuilder<String?>(
                      valueListenable: GlobalLoader.message,
                      builder: (context, message, _) => _LoaderCard(
                        message: message,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _LoaderCard extends StatelessWidget {
  const _LoaderCard({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              message ?? 'Please wait…',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
