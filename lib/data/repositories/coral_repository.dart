import '../models/coral_analysis_result.dart';

abstract class CoralRepository {
  Future<CoralAnalysisResult> analyzeCoralImage({
    required String imagePath,
    bool simulateError = false,
    double? presetHealth,
  });

  Future<List<CoralAnalysisResult>> getSavedAnalyses();
  Future<void> saveAnalysis(CoralAnalysisResult result);
}
