import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/zone_model.dart';

class MapFocusTarget {
  final LatLng location;
  final double zoom;
  final ZoneModel? targetZone;
  final String? spotName;

  const MapFocusTarget({
    required this.location,
    this.zoom = 15.5,
    this.targetZone,
    this.spotName,
  });
}

/// Holds a pending focus command for the map page
class MapFocusNotifier extends Notifier<MapFocusTarget?> {
  @override
  MapFocusTarget? build() => null;

  void setTarget(MapFocusTarget? target) {
    state = target;
  }
}

final mapFocusTargetProvider =
    NotifierProvider<MapFocusNotifier, MapFocusTarget?>(MapFocusNotifier.new);

/// Tracks active bottom navigation index: 0 = Peta, 1 = Scan, 2 = Rekomendasi
class BottomNavIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

final bottomNavIndexProvider =
    NotifierProvider<BottomNavIndexNotifier, int>(BottomNavIndexNotifier.new);

/// Helper to trigger navigation to map with coordinates
void focusMapLocation(
  WidgetRef ref, {
  required LatLng location,
  double zoom = 15.5,
  ZoneModel? targetZone,
  String? spotName,
}) {
  ref.read(mapFocusTargetProvider.notifier).setTarget(MapFocusTarget(
    location: location,
    zoom: zoom,
    targetZone: targetZone,
    spotName: spotName,
  ));
  ref.read(bottomNavIndexProvider.notifier).setIndex(0); // Switch to Map tab
}

void resetMapToPulauPari(WidgetRef ref) {
  ref.read(mapFocusTargetProvider.notifier).setTarget(const MapFocusTarget(
    location: AppConstants.pulauPariCenter,
    zoom: AppConstants.initialZoom,
  ));
}
