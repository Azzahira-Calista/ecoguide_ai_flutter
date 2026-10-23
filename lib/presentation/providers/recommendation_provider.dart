import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/management_recommendation.dart';
import '../../data/models/spot_recommendation.dart';
import 'repository_providers.dart';

enum SpotSortOption {
  terbaik('Terbaik', 'Skor kelayakan & kesehatan tertinggi'),
  tersepi('Tersepi', 'Kepadatan wisatawan paling minim'),
  terdekat('Terjauh dari Karang Rusak', 'Jarak proteksi zona karang rusak terpanjang');

  final String label;
  final String description;
  const SpotSortOption(this.label, this.description);
}

final spotsFutureProvider = FutureProvider<List<SpotRecommendation>>((ref) async {
  final repo = ref.watch(recommendationRepositoryProvider);
  return repo.getSnorkelingSpots();
});

final managementFutureProvider =
    FutureProvider<List<ManagementRecommendation>>((ref) async {
  final repo = ref.watch(recommendationRepositoryProvider);
  return repo.getManagementRecommendations();
});

class SpotSortNotifier extends Notifier<SpotSortOption> {
  @override
  SpotSortOption build() => SpotSortOption.terbaik;

  void setOption(SpotSortOption option) {
    state = option;
  }
}

final spotSortOptionProvider =
    NotifierProvider<SpotSortNotifier, SpotSortOption>(SpotSortNotifier.new);

final sortedSpotsProvider =
    Provider<AsyncValue<List<SpotRecommendation>>>((ref) {
  final spotsAsync = ref.watch(spotsFutureProvider);
  final sortOption = ref.watch(spotSortOptionProvider);

  return spotsAsync.whenData((spots) {
    final list = List<SpotRecommendation>.from(spots);
    switch (sortOption) {
      case SpotSortOption.terbaik:
        list.sort((a, b) => b.suitabilityScore.compareTo(a.suitabilityScore));
        break;
      case SpotSortOption.tersepi:
        // Rendah < Sedang < Ramai
        int crowdWeight(String crowd) {
          switch (crowd.toLowerCase()) {
            case 'rendah':
              return 1;
            case 'sedang':
              return 2;
            case 'ramai':
            case 'tinggi':
              return 3;
            default:
              return 2;
          }
        }
        list.sort((a, b) => crowdWeight(a.crowdLevel).compareTo(crowdWeight(b.crowdLevel)));
        break;
      case SpotSortOption.terdekat:
        list.sort((a, b) =>
            b.distanceFromUnhealthyCoral.compareTo(a.distanceFromUnhealthyCoral));
        break;
    }
    return list;
  });
});
