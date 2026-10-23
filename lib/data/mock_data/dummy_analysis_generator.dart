import 'dart:math';
import '../models/coral_analysis_result.dart';

class DummyAnalysisGenerator {
  DummyAnalysisGenerator._();

  static final Random _random = Random();

  /// Generates a realistic coral analysis result with health between 20% and 95%
  /// so that all UI statuses (Sehat, Sedang, Rusak, Kritis) can be demoed.
  static CoralAnalysisResult generate({
    required String imagePath,
    double? presetHealth,
  }) {
    // Generate overall health: 20.0 to 95.0%
    final double overallHealth = presetHealth ??
        (20.0 + _random.nextDouble() * 75.0);

    final String status;
    final String summaryText;
    final double healthy;
    final double bleaching;
    final double dead;

    if (overallHealth >= 75.0) {
      status = 'Sehat';
      healthy = overallHealth;
      bleaching = (100.0 - healthy) * 0.6;
      dead = 100.0 - healthy - bleaching;
      summaryText =
          'Kondisi terumbu karang tergolong SEHAT & PRIMA (Tutupan karang aktif ${healthy.toStringAsFixed(1)}%). Polip karang tampak hidup dengan pigmentasi zooxanthellae yang padat. Sangat ideal untuk wisata snorkeling edukatif berjarak aman.';
    } else if (overallHealth >= 50.0) {
      status = 'Sedang';
      healthy = overallHealth;
      bleaching = (100.0 - healthy) * 0.65;
      dead = 100.0 - healthy - bleaching;
      summaryText =
          'Kondisi terumbu karang dalam status WASPADA/SEDANG. Terdeteksi gejala pemutihan awal (bleaching ${bleaching.toStringAsFixed(1)}%) akibat fluktuasi suhu permukaan laut. Disarankan membatasi interaksi fisik langsung.';
    } else if (overallHealth >= 25.0) {
      status = 'Rusak';
      healthy = overallHealth;
      dead = (100.0 - healthy) * 0.6;
      bleaching = 100.0 - healthy - dead;
      summaryText =
          'Terumbu karang mengalami KERUSAKAN SIGNIFIKAN. Ditemukan fragmentasi karang bercabang patah dan koloni mikroalga menutupi karang mati (${dead.toStringAsFixed(1)}%). Memerlukan penanganan dan pemulihan konservasi.';
    } else {
      status = 'Kritis';
      healthy = overallHealth;
      dead = (100.0 - healthy) * 0.75;
      bleaching = 100.0 - healthy - dead;
      summaryText =
          'Kondisi KRITIS & SEKARAT (Mati: ${dead.toStringAsFixed(1)}%). Karang mengalami degradasi parah dengan keruntuhan struktur koloni (coral rubble). Zona ini harus segera diisolasi dari aktivitas wisata.';
    }

    final double aiConfidence = 89.0 + (_random.nextDouble() * 9.5);

    return CoralAnalysisResult(
      id: 'analysis-${DateTime.now().millisecondsSinceEpoch}',
      imagePath: imagePath,
      overallHealth: double.parse(overallHealth.toStringAsFixed(1)),
      status: status,
      healthyPercentage: double.parse(healthy.toStringAsFixed(1)),
      bleachingPercentage: double.parse(bleaching.toStringAsFixed(1)),
      deadCoralPercentage: double.parse(dead.toStringAsFixed(1)),
      aiConfidence: double.parse(aiConfidence.toStringAsFixed(1)),
      summaryText: summaryText,
      analyzedAt: DateTime.now(),
    );
  }
}
