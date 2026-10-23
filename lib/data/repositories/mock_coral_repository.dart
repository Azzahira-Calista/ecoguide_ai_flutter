import 'dart:math';
import '../mock_data/dummy_analysis_generator.dart';
import '../models/coral_analysis_result.dart';
import 'coral_repository.dart';

class MockCoralRepository implements CoralRepository {
  final List<CoralAnalysisResult> _history = [];
  final Random _random = Random();

  @override
  Future<CoralAnalysisResult> analyzeCoralImage({
    required String imagePath,
    bool simulateError = false,
    double? presetHealth,
  }) async {
    // Simulated delay 2.2 seconds to showcase multi-stage scanning animation
    await Future.delayed(const Duration(milliseconds: 2200));

    // Simulated 10% random failure or explicit failure switch
    if (simulateError || _random.nextDouble() < 0.10) {
      throw Exception('Gagal menganalisis citra: Sinyal bawah laut terganggu atau resolusi citra tidak mencukupi.');
    }

    final result = DummyAnalysisGenerator.generate(
      imagePath: imagePath,
      presetHealth: presetHealth,
    );

    // Save to local in-memory history
    _history.insert(0, result);
    return result;
  }

  @override
  Future<List<CoralAnalysisResult>> getSavedAnalyses() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.unmodifiable(_history);
  }

  @override
  Future<void> saveAnalysis(CoralAnalysisResult result) async {
    if (!_history.any((item) => item.id == result.id)) {
      _history.insert(0, result);
    }
  }
}
