/// A bus's current position along its route, expressed as a stop index plus
/// progress toward the next stop (0.0–1.0) rather than raw GPS coordinates.
///
/// There is no fleet GPS hardware behind this app, so — exactly like every
/// other feature here — "live tracking" runs in a demo-mode simulation that
/// advances on its own. Swapping in real coordinates later only means
/// replacing [BusLocationRepositoryImpl]'s demo branch with one that reads
/// from the driver app / GPS unit that would feed the same stream.
class BusLocationEntity {
  const BusLocationEntity({
    required this.busId,
    required this.stops,
    required this.currentStopIndex,
    required this.progressToNextStop,
    required this.etaMinutesToNextStop,
    required this.updatedAt,
  });

  final String busId;
  final List<String> stops;
  final int currentStopIndex;

  /// 0.0 = just left [currentStopName], 1.0 = arriving at [nextStopName].
  final double progressToNextStop;
  final int etaMinutesToNextStop;
  final DateTime updatedAt;

  String get currentStopName =>
      stops[currentStopIndex.clamp(0, stops.length - 1)];

  String? get nextStopName {
    final nextIndex = currentStopIndex + 1;
    return nextIndex < stops.length ? stops[nextIndex] : null;
  }

  bool get hasArrived => nextStopName == null;
}
