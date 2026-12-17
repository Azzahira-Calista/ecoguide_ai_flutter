import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_services.dart' show ApiException;
import '../../../core/api/models/analysis_summary.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/repositories/http_coral_repository.dart';
import '../../providers/history_provider.dart';
import '../../providers/repository_providers.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  // ---------- aksi ----------

  Future<void> _open(
      BuildContext context, WidgetRef ref, AnalysisSummary item) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final detail =
          await ref.read(apiServiceProvider).getAnalysis(item.analysisId);
      final result = HttpCoralRepository.fromApi(
        detail,
        item.fullImageUrl ?? '', // URL foto di server (dipakai halaman hasil)
        analyzedAt: item.createdAt,
      );
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop(); // tutup loading
      context.push('/result', extra: result);
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      _snack(context,
          e is ApiException ? e.message : 'Gagal membuka detail analisis.');
    }
  }

  Future<void> _delete(
      BuildContext context, WidgetRef ref, AnalysisSummary item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus analisis ini?'),
        content: const Text('Foto dan hasil analisis akan dihapus dari server.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ref.read(apiServiceProvider).deleteAnalysis(item.analysisId);
      ref.invalidate(historyProvider);
      if (context.mounted) _snack(context, 'Analisis dihapus.');
    } catch (e) {
      if (context.mounted) {
        _snack(context, e is ApiException ? e.message : 'Gagal menghapus.');
      }
    }
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  // ---------- tampilan ----------

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pemindaian',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: history.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _ErrorView(
            message: e is ApiException ? e.message : 'Gagal memuat riwayat.',
            onRetry: () => ref.invalidate(historyProvider),
          ),
          data: (page) => RefreshIndicator(
            onRefresh: () => ref.refresh(historyProvider.future),
            child: page.items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Icon(Icons.history_rounded, size: 56, color: Colors.grey),
                      SizedBox(height: 12),
                      Center(child: Text('Belum ada riwayat pemindaian.')),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: page.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final item = page.items[i];
                      return _HistoryTile(
                        item: item,
                        isDark: isDark,
                        onTap: () => _open(context, ref, item),
                        onDelete: () => _delete(context, ref, item),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.item,
    required this.isDark,
    required this.onTap,
    required this.onDelete,
  });

  final AnalysisSummary item;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  Color get _riskColor {
    switch (item.riskLevel) {
      case 'high':
        return AppColors.riskCritical;
      case 'moderate':
        return AppColors.riskMedium;
      case 'low':
        return AppColors.riskLow;
      default:
        return Colors.grey;
    }
  }

  String get _riskLabel {
    switch (item.riskLevel) {
      case 'high':
        return 'Risiko Tinggi';
      case 'moderate':
        return 'Risiko Sedang';
      case 'low':
        return 'Risiko Rendah';
      default:
        return 'Risiko -';
    }
  }

  String _date(DateTime? d) {
    if (d == null) return '-';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final subColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final isHealthy = item.predictedClass == 'healthy';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _riskColor.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: item.fullImageUrl == null
                  ? _placeholder()
                  : Image.network(
                      item.fullImageUrl!,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isHealthy ? 'Karang Sehat' : 'Karang Bleaching',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Keyakinan ${(item.confidence * 100).toStringAsFixed(1)}% · ${_date(item.createdAt)}',
                    style: TextStyle(fontSize: 11.5, color: subColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.riskScore == null
                        ? _riskLabel
                        : '$_riskLabel (${item.riskScore!.toStringAsFixed(1)})',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _riskColor),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        width: 64,
        height: 64,
        color: Colors.black12,
        child: const Icon(Icons.image_not_supported_outlined, size: 22),
      );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}