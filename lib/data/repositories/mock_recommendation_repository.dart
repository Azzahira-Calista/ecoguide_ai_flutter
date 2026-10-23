import '../mock_data/dummy_recommendations.dart';
import '../models/management_recommendation.dart';
import '../models/spot_recommendation.dart';
import 'recommendation_repository.dart';

class MockRecommendationRepository implements RecommendationRepository {
  final Duration simulatedDelay;

  MockRecommendationRepository({
    this.simulatedDelay = const Duration(milliseconds: 1200),
  });

  @override
  Future<List<SpotRecommendation>> getSnorkelingSpots() async {
    await Future.delayed(simulatedDelay);
    return List<SpotRecommendation>.from(DummyRecommendations.spots);
  }

  @override
  Future<List<ManagementRecommendation>> getManagementRecommendations() async {
    await Future.delayed(simulatedDelay);
    return List<ManagementRecommendation>.from(
        DummyRecommendations.managementActions);
  }
}
