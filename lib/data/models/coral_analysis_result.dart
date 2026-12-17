import 'dart:typed_data';

class CoralAnalysisResult {
  final String id;
  final String imagePath;
  final double overallHealth; // 0-100, probabilitas kelas "healthy"
  final String status; // 'Sehat', 'Sedang', 'Rusak', 'Kritis'
  final double healthyPercentage;
  final double bleachingPercentage;
  final double deadCoralPercentage; // tidak dihasilkan API (selalu 0); hanya untuk mock
  final double aiConfidence;
  final String summaryText;
  final DateTime analyzedAt;

  // ---- Field baru dari API (null untuk data mock) ----
  final Uint8List? enhancedImage; // JPEG hasil CLAHE
  final double? riskScore; // 0-100
  final String? riskLevel; // low | moderate | high | undetermined
  final String? riskExplanation;
  final List<String> recommendations;
  final String? aiNote;
  final bool usesDummyData;
  final String? mainStressor;

  const CoralAnalysisResult({
    required this.id,
    required this.imagePath,
    required this.overallHealth,
    required this.status,
    required this.healthyPercentage,
    required this.bleachingPercentage,
    required this.deadCoralPercentage,
    required this.aiConfidence,
    required this.summaryText,
    required this.analyzedAt,
    this.enhancedImage,
    this.riskScore,
    this.riskLevel,
    this.riskExplanation,
    this.recommendations = const [],
    this.aiNote,
    this.usesDummyData = false,
    this.mainStressor,
  });

  factory CoralAnalysisResult.fromJson(Map<String, dynamic> json) {
    return CoralAnalysisResult(
      id: json['id'] as String,
      imagePath: json['image_path'] as String? ?? (json['imagePath'] as String? ?? ''),
      overallHealth: (json['overall_health'] as num).toDouble(),
      status: json['status'] as String,
      healthyPercentage: (json['healthy_percentage'] as num).toDouble(),
      bleachingPercentage: (json['bleaching_percentage'] as num).toDouble(),
      deadCoralPercentage: (json['dead_coral_percentage'] as num?)?.toDouble() ?? 0,
      aiConfidence: (json['ai_confidence'] as num).toDouble(),
      summaryText: json['summary_text'] as String,
      analyzedAt: DateTime.tryParse(json['analyzed_at'] as String? ?? '') ?? DateTime.now(),
      riskScore: (json['risk_score'] as num?)?.toDouble(),
      riskLevel: json['risk_level'] as String?,
      riskExplanation: json['risk_explanation'] as String?,
      recommendations:
          (json['recommendations'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      aiNote: json['ai_note'] as String?,
      usesDummyData: json['uses_dummy_data'] as bool? ?? false,
      mainStressor: json['main_stressor'] as String?,
    );
  }

  // enhancedImage sengaja tidak ikut di-serialize (besar, bisa dibuat ulang)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_path': imagePath,
      'overall_health': overallHealth,
      'status': status,
      'healthy_percentage': healthyPercentage,
      'bleaching_percentage': bleachingPercentage,
      'dead_coral_percentage': deadCoralPercentage,
      'ai_confidence': aiConfidence,
      'summary_text': summaryText,
      'analyzed_at': analyzedAt.toIso8601String(),
      'risk_score': riskScore,
      'risk_level': riskLevel,
      'risk_explanation': riskExplanation,
      'recommendations': recommendations,
      'ai_note': aiNote,
      'uses_dummy_data': usesDummyData,
      'main_stressor': mainStressor,
    };
  }
}