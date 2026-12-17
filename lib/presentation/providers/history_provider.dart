import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/models/analysis_summary.dart';
import 'repository_providers.dart';

/// Daftar riwayat dari server (50 terbaru). Panggil ref.invalidate() untuk memuat ulang.
final historyProvider = FutureProvider.autoDispose<AnalysisPage>((ref) {
  return ref.watch(apiServiceProvider).listAnalyses(limit: 50);
});