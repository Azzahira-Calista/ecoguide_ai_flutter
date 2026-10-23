import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/coral_analysis_result.dart';
import '../../providers/map_navigation_provider.dart';
import '../../providers/scan_provider.dart';
import '../../widgets/before_after_slider.dart';
import '../../widgets/health_gauge.dart';
import '../../widgets/primary_button.dart';

class AnalysisResultPage extends ConsumerStatefulWidget {
  final CoralAnalysisResult result;

  const AnalysisResultPage({
    super.key,
    required this.result,
  });

  @override
  ConsumerState<AnalysisResultPage> createState() => _AnalysisResultPageState();
}

class _AnalysisResultPageState extends ConsumerState<AnalysisResultPage> {
  bool _isSaved = false;

  void _shareResult() {
    final text = 'Hasil Analisis Terumbu Karang EcoGuide AI (Pulau Pari):\n'
        '• Skor Kesehatan: ${widget.result.overallHealth}%\n'
        '• Status: ${widget.result.status}\n'
        '• Tutupan Karang Sehat: ${widget.result.healthyPercentage}%\n'
        '• Pemutihan (Bleaching): ${widget.result.bleachingPercentage}%\n'
        '• Karang Mati/Alga: ${widget.result.deadCoralPercentage}%\n'
        '• Tingkat Keyakinan AI: ${widget.result.aiConfidence}%\n'
        'Platform Tata Kelola Wisata Bahari Pulau Pari.';

    try {
      SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: 'EcoGuide AI - Analisis Karang Pulau Pari'
        )
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Teks hasil analisis berhasil disiapkan untuk dibagikan.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _saveToHistory() {
    ref.read(scanProvider.notifier).saveCurrentToHistory();
    setState(() {
      _isSaved = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hasil analisis berhasil disimpan ke riwayat lokal.'),
        backgroundColor: AppColors.tealPrimary,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final status = CoralHealthStatus.fromHealthScore(result.overallHealth);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hasil Diagnosis Karang',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: _isSaved ? 'Tersimpan' : 'Simpan ke Riwayat',
            icon: Icon(
              _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: _isSaved ? AppColors.tealPrimary : null,
            ),
            onPressed: _saveToHistory,
          ),
          IconButton(
            tooltip: 'Bagikan Hasil',
            icon: const Icon(Icons.share_rounded),
            onPressed: _shareResult,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Big Animated Circular Gauge for Coral Health %
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: status.color.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  children: [
                    HealthGauge(
                      value: result.overallHealth,
                      label: 'Indeks Kesehatan',
                      size: 200,
                      isRiskIndex: false,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: status.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: status.color.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(status.icon, size: 16, color: status.color),
                          const SizedBox(width: 6),
                          Text(
                            'Status Terumbu: ${status.label.toUpperCase()}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: status.color,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 2. Before-After Slider (Draggable Divider)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Restorasi Citra AI (Sebelum & Sesudah)',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Geser garis divider',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  BeforeAfterSlider(
                    imagePath: result.imagePath,
                    height: 240,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 3. Breakdown Cards (Healthy %, Bleaching %, Dead Coral %, AI Confidence)
              Text(
                'Rincian Segmentasi AI',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Karang Sehat',
                      value: '${result.healthyPercentage}%',
                      color: AppColors.riskLow,
                      icon: Icons.eco_rounded,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Bleaching',
                      value: '${result.bleachingPercentage}%',
                      color: AppColors.riskMedium,
                      icon: Icons.wb_sunny_rounded,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Karang Mati / Alga',
                      value: '${result.deadCoralPercentage}%',
                      color: AppColors.riskCritical,
                      icon: Icons.cancel_rounded,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Akurasi Model AI',
                      value: '${result.aiConfidence}%',
                      color: AppColors.tealPrimary,
                      icon: Icons.psychology_rounded,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 4. AI Summary Text
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceElevatedDark
                      : AppColors.oceanLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.oceanBlue.withValues(alpha: 0.15),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.smart_toy_rounded,
                          size: 18,
                          color: AppColors.oceanNavy,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Catatan Evaluasi Ekosistem AI',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.aquaAccent
                                : AppColors.oceanNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      result.summaryText,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textPrimaryLight.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 5. Button "Lihat Rekomendasi Lokasi" -> Goes to Rekomendasi Tab
              PrimaryButton(
                text: 'Lihat Rekomendasi Lokasi Aman',
                icon: Icons.explore_rounded,
                onPressed: () {
                  // Switch bottom nav to tab 2 (Rekomendasi)
                  ref.read(bottomNavIndexProvider.notifier).setIndex(2);
                  context.go('/recommendations');
                },
              ),

              const SizedBox(height: 12),

              // Scan another button
              OutlinedButton.icon(
                onPressed: () {
                  ref.read(scanProvider.notifier).reset();
                  context.pop();
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Pindai Foto Lain'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
