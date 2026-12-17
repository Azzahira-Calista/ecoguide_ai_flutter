import '../api_constant.dart';

class AnalysisSummary {
  AnalysisSummary({
    required this.analysisId,
    required this.createdAt,
    required this.predictedClass,
    required this.confidence,
    this.latitude,
    this.longitude,
    this.riskScore,
    this.riskLevel,
    this.imageUrl,
  });

  final String analysisId;
  final DateTime? createdAt;
  final String predictedClass; // "healthy" / "bleached"
  final double confidence;
  final double? latitude;
  final double? longitude;
  final double? riskScore;
  final String? riskLevel; // "low" / "moderate" / "high"
  final String? imageUrl; // relatif

  String? get fullImageUrl =>
      imageUrl == null ? null : ApiConstants.mediaUrl(imageUrl!);

  factory AnalysisSummary.fromJson(Map<String, dynamic> j) => AnalysisSummary(
        analysisId: j['analysis_id'] as String,
        createdAt: DateTime.tryParse(j['created_at']?.toString() ?? '')?.toLocal(),
        predictedClass: j['predicted_class']?.toString() ?? '-',
        confidence: (j['confidence'] as num?)?.toDouble() ?? 0,
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
        riskScore: (j['risk_score'] as num?)?.toDouble(),
        riskLevel: j['risk_level'] as String?,
        imageUrl: j['image_url'] as String?,
      );
}

class AnalysisPage {
  AnalysisPage({required this.items, required this.total});
  final List<AnalysisSummary> items;
  final int total;
}