import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/coral_repository.dart';
import '../../data/repositories/mock_coral_repository.dart';
import '../../data/repositories/mock_recommendation_repository.dart';
import '../../data/repositories/mock_zone_repository.dart';
import '../../data/repositories/recommendation_repository.dart';
import '../../data/repositories/zone_repository.dart';

/// Dependency injection providers for Repositories.
/// In the future, replacing `Mock*Repository` with `Http*Repository`
/// will seamlessly transition the app to live backend APIs without altering any UI.

final zoneRepositoryProvider = Provider<ZoneRepository>((ref) {
  return MockZoneRepository();
});

final coralRepositoryProvider = Provider<CoralRepository>((ref) {
  return MockCoralRepository();
});

final recommendationRepositoryProvider = Provider<RecommendationRepository>((ref) {
  return MockRecommendationRepository();
});
