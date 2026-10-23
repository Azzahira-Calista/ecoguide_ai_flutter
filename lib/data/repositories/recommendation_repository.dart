import '../models/management_recommendation.dart';
import '../models/spot_recommendation.dart';

abstract class RecommendationRepository {
  Future<List<SpotRecommendation>> getSnorkelingSpots();
  Future<List<ManagementRecommendation>> getManagementRecommendations();
}
