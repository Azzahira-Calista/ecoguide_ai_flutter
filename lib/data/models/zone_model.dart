import 'package:latlong2/latlong.dart';

class ZoneModel {
  final String id;
  final String name;
  final double lat;
  final double lng;
  final int riskIndex; // 0 - 100
  final String riskLevel; // 'Aman', 'Waspada', 'Tinggi', 'Kritis'
  final List<String> reasons;
  final String recommendedAction;

  const ZoneModel({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.riskIndex,
    required this.riskLevel,
    required this.reasons,
    required this.recommendedAction,
  });

  LatLng get coordinates => LatLng(lat, lng);

  factory ZoneModel.fromJson(Map<String, dynamic> json) {
    return ZoneModel(
      id: json['id'] as String,
      name: json['name'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      riskIndex: json['risk_index'] as int? ?? (json['riskIndex'] as int? ?? 0),
      riskLevel: json['risk_level'] as String? ?? (json['riskLevel'] as String? ?? 'Aman'),
      reasons: (json['reasons'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      recommendedAction: json['recommended_action'] as String? ?? (json['recommendedAction'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lat': lat,
      'lng': lng,
      'risk_index': riskIndex,
      'risk_level': riskLevel,
      'reasons': reasons,
      'recommended_action': recommendedAction,
    };
  }
}
