import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/api_services.dart' show ApiException;
import '../../data/models/coral_analysis_result.dart';
import 'repository_providers.dart';

class ScanState {
  final String? imagePath;
  final bool isAnalyzing;
  final int stageIndex;
  final String stageText;
  final String? error;
  final int? errorStatusCode; // dari ApiException (422 = bukan terumbu karang)
  final CoralAnalysisResult? result;
  final bool forceFailure;
  final List<CoralAnalysisResult> savedHistory;

  const ScanState({
    this.imagePath,
    this.isAnalyzing = false,
    this.stageIndex = 0,
    this.stageText = 'Mempersiapkan citra terumbu karang…',
    this.error,
    this.errorStatusCode,
    this.result,
    this.forceFailure = false,
    this.savedHistory = const [],
  });

  bool get hasImage => imagePath != null && imagePath!.isNotEmpty;

  ScanState copyWith({
    String? imagePath,
    bool? isAnalyzing,
    int? stageIndex,
    String? stageText,
    String? error,
    int? errorStatusCode,
    CoralAnalysisResult? result,
    bool? forceFailure,
    List<CoralAnalysisResult>? savedHistory,
    bool clearImage = false,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return ScanState(
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      stageIndex: stageIndex ?? this.stageIndex,
      stageText: stageText ?? this.stageText,
      error: clearError ? null : (error ?? this.error),
      errorStatusCode:
          clearError ? null : (errorStatusCode ?? this.errorStatusCode),
      result: clearResult ? null : (result ?? this.result),
      forceFailure: forceFailure ?? this.forceFailure,
      savedHistory: savedHistory ?? this.savedHistory,
    );
  }
}

class ScanNotifier extends Notifier<ScanState> {
  final ImagePicker _picker = ImagePicker();

  static const List<String> _stages = [
    'Memvalidasi foto terumbu karang…',
    'Meningkatkan kualitas citra (CLAHE)…',
    'Mengklasifikasikan kondisi karang…',
    'Menghitung skor risiko pesisir…',
  ];

  @override
  ScanState build() => const ScanState();

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked != null) {
        state = state.copyWith(
          imagePath: picked.path,
          clearError: true,
          clearResult: true,
        );
      }
    } catch (e) {
      state = state.copyWith(
        error:
            'Tidak dapat membuka ${source == ImageSource.camera ? "kamera" : "galeri"}: $e',
      );
    }
  }

  void removeImage() {
    state = state.copyWith(
      clearImage: true,
      clearError: true,
      clearResult: true,
    );
  }

  void toggleForceFailure() {
    state = state.copyWith(forceFailure: !state.forceFailure);
  }

  Future<CoralAnalysisResult?> analyzeImage() async {
    final path = state.imagePath;
    if (path == null || state.isAnalyzing) return null;

    state = state.copyWith(
      isAnalyzing: true,
      clearError: true,
      stageIndex: 0,
      stageText: _stages[0],
    );

    // Teks tahap maju tiap 2 detik dan berhenti di tahap terakhir
    int currentStage = 0;
    final stageTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!state.isAnalyzing) {
        timer.cancel();
        return;
      }
      if (currentStage < _stages.length - 1) {
        currentStage++;
        state = state.copyWith(
          stageIndex: currentStage,
          stageText: _stages[currentStage],
        );
      }
    });

    try {
      final repo = ref.read(coralRepositoryProvider);
      final analysisResult = await repo.analyzeCoralImage(
        imagePath: path,
        simulateError: state.forceFailure,
      );

      stageTimer.cancel();
      state = state.copyWith(
        isAnalyzing: false,
        result: analysisResult,
        clearError: true,
      );
      return analysisResult;
    } on ApiException catch (e) {
      stageTimer.cancel();
      state = state.copyWith(
        isAnalyzing: false,
        error: e.message,
        errorStatusCode: e.statusCode,
      );
      return null;
    } catch (e) {
      stageTimer.cancel();
      state = state.copyWith(
        isAnalyzing: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
      return null;
    }
  }

  void saveCurrentToHistory() {
    final current = state.result;
    if (current == null) return;
    if (!state.savedHistory.any((item) => item.id == current.id)) {
      state = state.copyWith(
        savedHistory: [current, ...state.savedHistory],
      );
      ref.read(coralRepositoryProvider).saveAnalysis(current);
    }
  }

  void reset() {
    state = const ScanState();
  }
}

final scanProvider =
    NotifierProvider<ScanNotifier, ScanState>(ScanNotifier.new);