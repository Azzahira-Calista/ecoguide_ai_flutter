import 'package:latlong2/latlong.dart';

class SpotRecommendation {
  final String id;
  final int rank;
  final String name;
  final double healthScore; // 0 - 100
  final String crowdLevel; // 'Rendah', 'Sedang', 'Ramai'
  final int suitabilityScore; // 0 - 100
  final String reason;
  final double distanceFromUnhealthyCoral; // in meters
  final double lat;
  final double lng;
  final bool avoidDamagedReefTag;

  const SpotRecommendation({
    required this.id,
    required this.rank,
    required this.name,
    required this.healthScore,
    required this.crowdLevel,
    required this.suitabilityScore,
    required this.reason,
    required this.distanceFromUnhealthyCoral,
    required this.lat,
    required this.lng,
    this.avoidDamagedReefTag = true,
  });

  LatLng get coordinates => LatLng(lat, lng);

  factory SpotRecommendation.fromJson(Map<String, dynamic> json) {
    return SpotRecommendation(
      id: json['id'] as String,
      rank: json['rank'] as int? ?? 1,
      name: json['name'] as String,
      healthScore: (json['health_score'] as num).toDouble(),
      crowdLevel: json['crowd_level'] as String,
      suitabilityScore: json['suitability_score'] as int,
      reason: json['reason'] as String,
      distanceFromUnhealthyCoral: (json['distance_from_unhealthy_coral'] as num).toDouble(),
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      avoidDamagedReefTag: json['avoid_damaged_reef_tag'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rank': rank,
      'name': name,
      'health_score': healthScore,
      'crowd_level': crowdLevel,
      'suitability_score': suitabilityScore,
      'reason': reason,
      'distance_from_unhealthy_coral': distanceFromUnhealthyCoral,
      'lat': lat,
      'lng': lng,
      'avoid_damaged_reef_tag': avoidDamagedReefTag,
    };
  }
}
