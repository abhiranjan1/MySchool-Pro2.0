import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/presentation/providers/bus_tracking_provider.dart';
import 'package:edu_connect/presentation/providers/my_profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Live (simulated) bus tracking for the signed-in user's linked student.
/// See [BusLocationEntity] for why this shows stop-progress rather than a
/// map — there's no real fleet GPS behind this app yet.
class BusTrackingView extends ConsumerWidget {
  const BusTrackingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(myStudentProvider);

    return studentAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load bus details',
        message: '$error',
        isError: true,
      ),
      data: (student) {
        if (student == null) {
          return const EmptyState(
            icon: Icons.person_off_outlined,
            title: 'No linked student record',
          );
        }
        return _BusForStudent(studentId: student.id);
      },
    );
  }
}

class _BusForStudent extends ConsumerWidget {
  const _BusForStudent({required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busIdAsync = ref.watch(busIdForStudentProvider(studentId));

    return busIdAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load bus details',
        message: '$error',
        isError: true,
      ),
      data: (busId) {
        if (busId == null) {
          return const EmptyState(
            icon: Icons.directions_bus_outlined,
            title: 'No bus assigned',
            message: 'This student is not registered for school transport.',
          );
        }
        return _BusTrackingBody(busId: busId);
      },
    );
  }
}

class _BusTrackingBody extends ConsumerWidget {
  const _BusTrackingBody({required this.busId});

  final String busId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busAsync = ref.watch(busByIdProvider(busId));
    final locationAsync = ref.watch(busLocationProvider(busId));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        busAsync.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => Text('Could not load bus: $error'),
          data: (bus) {
            if (bus == null) {
              return const EmptyState(
                icon: Icons.directions_bus_outlined,
                title: 'Bus not found',
              );
            }
            return GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.directions_bus, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        '${bus.number} · ${bus.routeName}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Driver: ${bus.driverName} · ${bus.driverPhone}'),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        locationAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => EmptyState(
            icon: Icons.error_outline,
            title: 'Could not load live location',
            message: '$error',
            isError: true,
          ),
          data: (location) {
            return GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.hasArrived ? 'Arrived' : 'En route',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text('Currently near: ${location.currentStopName}'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: location.progressToNextStop.clamp(0, 1),
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 8),
                  if (location.nextStopName != null)
                    Text(
                      'Next stop: ${location.nextStopName} · '
                      'ETA ${location.etaMinutesToNextStop} min',
                    )
                  else
                    const Text('This is the final stop on the route.'),
                  const SizedBox(height: 8),
                  Text(
                    'Updated ${_secondsAgo(location.updatedAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  static String _secondsAgo(DateTime time) {
    final diff = DateTime.now().difference(time).inSeconds;
    if (diff < 5) return 'just now';
    return '${diff}s ago';
  }
}
