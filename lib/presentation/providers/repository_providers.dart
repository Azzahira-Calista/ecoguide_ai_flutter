import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_services.dart';
import '../../data/repositories/coral_repository.dart';
import '../../data/repositories/http_coral_repository.dart';
import '../../data/repositories/mock_recommendation_repository.dart';
import '../../data/repositories/mock_zone_repository.dart';
import '../../data/repositories/recommendation_repository.dart';
import '../../data/repositories/zone_repository.dart';

/// Dependency injection providers for Repositories.

final zoneRepositoryProvider = Provider<ZoneRepository>((ref) {
  return MockZoneRepository();
});

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final coralRepositoryProvider = Provider<CoralRepository>((ref) {
  return HttpCoralRepository(ref.watch(apiServiceProvider));
});

final recommendationRepositoryProvider = Provider<RecommendationRepository>((ref) {
  return MockRecommendationRepository();
});