import 'dart:io';

import '../../core/api/api_services.dart' show ApiException, ApiService;
import '../../core/api/models/coral_analysis.dart' show CoralAnalysis;
import '../models/coral_analysis_result.dart';
import 'coral_repository.dart';

class HttpCoralRepository implements CoralRepository {
  HttpCoralRepository(this._api);

  final ApiService _api;
  final List<CoralAnalysisResult> _history = []; // riwayat lokal (server juga menyimpan sendiri)

  static const _stressorLabels = {
    'sea_surface_temp_c': 'Suhu permukaan laut',
    'turbidity_ntu': 'Kekeruhan air',
    'sedimentation_mg_cm2_day': 'Sedimentasi',
    'water_quality_index': 'Kualitas air',
  };

  @override
  Future<CoralAnalysisResult> analyzeCoralImage({
    required String imagePath,
    bool simulateError = false,
    double? presetHealth, // hanya dipakai mock
  }) async {
    if (simulateError) {
      throw ApiException(0, 'Simulasi kegagalan analisis (mode uji).');
    }
    // Lokasi tidak dikirim -> ApiService memakai default Pulau Pari
    final r = await _api.analyzeCoral(image: File(imagePath));
    return fromApi(r, imagePath);
  }

  /// Dipakai juga oleh halaman riwayat (HistoryPage).
  static CoralAnalysisResult fromApi(
    CoralAnalysis r,
    String imagePath, {
    DateTime? analyzedAt,
  }) {
    double pct(double? p) => double.parse(((p ?? 0) * 100).toStringAsFixed(1));

    final health = r.healthIndexPercent ?? pct(r.probabilities['healthy']);
    final conf = pct(r.confidence);

    final summary = r.ai?.ringkasanKondisi ??
        'Ringkasan AI tidak tersedia saat ini. Model memperkirakan karang '
            '${r.isHealthy ? "dalam kondisi sehat" : "mengalami pemutihan (bleaching)"} '
            'dengan keyakinan $conf%.';

    final recs = (r.ai?.rekomendasiKonservasi.isNotEmpty ?? false)
        ? r.ai!.rekomendasiKonservasi
        : r.recommendations.map((e) => e.description).toList();

    final note = r.ai?.catatan;

    return CoralAnalysisResult(
      id: r.analysisId,
      imagePath: imagePath,
      overallHealth: health,
      status: _statusLabel(health),
      healthyPercentage: pct(r.probabilities['healthy']),
      bleachingPercentage: pct(r.probabilities['bleached']),
      deadCoralPercentage: 0,
      aiConfidence: conf,
      summaryText: summary,
      analyzedAt: analyzedAt ?? DateTime.now(),
      enhancedImage: r.enhancedImage,
      riskScore: r.coastalRisk.score,
      riskLevel: r.coastalRisk.level,
      riskExplanation: r.ai?.penjelasanRisiko,
      recommendations: recs,
      aiNote: (note == null || note.trim().isEmpty) ? null : note,
      usesDummyData: r.coastalRisk.usesDummyData,
      mainStressor: _stressorLabels[r.coastalRisk.mainStressor],
    );
  }

  // Samakan ambang ini dengan CoralHealthStatus.fromHealthScore di formatters.dart
  static String _statusLabel(double health) {
    if (health >= 75) return 'Sehat';
    if (health >= 50) return 'Sedang';
    if (health >= 30) return 'Rusak';
    return 'Kritis';
  }

  @override
  Future<List<CoralAnalysisResult>> getSavedAnalyses() async =>
      List.unmodifiable(_history);

  @override
  Future<void> saveAnalysis(CoralAnalysisResult result) async {
    if (!_history.any((e) => e.id == result.id)) _history.insert(0, result);
  }
}