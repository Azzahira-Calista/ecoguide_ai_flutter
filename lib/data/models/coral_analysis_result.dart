class CoralAnalysisResult {
  final String id;
  final String imagePath;
  final double overallHealth; // 20.0 - 95.0%
  final String status; // 'Sehat', 'Sedang', 'Rusak', 'Kritis'
  final double healthyPercentage;
  final double bleachingPercentage;
  final double deadCoralPercentage;
  final double aiConfidence; // e.g. 94.2%
  final String summaryText;
  final DateTime analyzedAt;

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
  });

  factory CoralAnalysisResult.fromJson(Map<String, dynamic> json) {
    return CoralAnalysisResult(
      id: json['id'] as String,
      imagePath: json['image_path'] as String? ?? (json['imagePath'] as String? ?? ''),
      overallHealth: (json['overall_health'] as num).toDouble(),
      status: json['status'] as String,
      healthyPercentage: (json['healthy_percentage'] as num).toDouble(),
      bleachingPercentage: (json['bleaching_percentage'] as num).toDouble(),
      deadCoralPercentage: (json['dead_coral_percentage'] as num).toDouble(),
      aiConfidence: (json['ai_confidence'] as num).toDouble(),
      summaryText: json['summary_text'] as String,
      analyzedAt: DateTime.tryParse(json['analyzed_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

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
    };
  }
}
