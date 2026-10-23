import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/zone_model.dart';
import 'repository_providers.dart';

final zonesFutureProvider = FutureProvider<List<ZoneModel>>((ref) async {
  final repository = ref.watch(zoneRepositoryProvider);
  return repository.getZones();
});

/// Filter chips: 'Semua', 'Aman', 'Waspada', 'Bahaya'
class ZoneFilterNotifier extends Notifier<String> {
  @override
  String build() => 'Semua';

  void setFilter(String filter) {
    state = filter;
  }
}

final zoneFilterProvider =
    NotifierProvider<ZoneFilterNotifier, String>(ZoneFilterNotifier.new);

/// Selected zone for bottom sheet inspection
class SelectedZoneNotifier extends Notifier<ZoneModel?> {
  @override
  ZoneModel? build() => null;

  void select(ZoneModel? zone) {
    state = zone;
  }
}

final selectedZoneProvider =
    NotifierProvider<SelectedZoneNotifier, ZoneModel?>(SelectedZoneNotifier.new);

/// Filtered zones based on active chip
final filteredZonesProvider = Provider<AsyncValue<List<ZoneModel>>>((ref) {
  final zonesAsync = ref.watch(zonesFutureProvider);
  final filter = ref.watch(zoneFilterProvider);

  return zonesAsync.whenData((zones) {
    if (filter == 'Semua') return zones;
    if (filter == 'Aman') {
      return zones.where((z) => z.riskLevel.toLowerCase() == 'aman').toList();
    }
    if (filter == 'Waspada') {
      return zones.where((z) => z.riskLevel.toLowerCase() == 'waspada').toList();
    }
    if (filter == 'Bahaya') {
      return zones
          .where((z) =>
              z.riskLevel.toLowerCase() == 'tinggi' ||
              z.riskLevel.toLowerCase() == 'kritis')
          .toList();
    }
    return zones;
  });
});

class ZoneSummaryData {
  final int total;
  final int aman;
  final int waspada;
  final int tinggi;
  final int kritis;

  const ZoneSummaryData({
    required this.total,
    required this.aman,
    required this.waspada,
    required this.tinggi,
    required this.kritis,
  });
}

final zoneSummaryProvider = Provider<ZoneSummaryData>((ref) {
  final zonesAsync = ref.watch(zonesFutureProvider);
  return zonesAsync.maybeWhen(
    data: (zones) {
      int aman = 0;
      int waspada = 0;
      int tinggi = 0;
      int kritis = 0;

      for (final z in zones) {
        final level = z.riskLevel.toLowerCase();
        if (level == 'aman') {
          aman++;
        } else if (level == 'waspada') {
          waspada++;
        } else if (level == 'tinggi') {
          tinggi++;
        } else if (level == 'kritis') {
          kritis++;
        }
      }

      return ZoneSummaryData(
        total: zones.length,
        aman: aman,
        waspada: waspada,
        tinggi: tinggi,
        kritis: kritis,
      );
    },
    orElse: () => const ZoneSummaryData(
      total: 0,
      aman: 0,
      waspada: 0,
      tinggi: 0,
      kritis: 0,
    ),
  );
});
