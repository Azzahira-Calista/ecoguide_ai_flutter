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

    // Cegah duplikasi: catatan Gemini yang hanya mengulang info "data contoh"
  bool _mentionsDummyData(String note) {
    final n = note.toLowerCase();
    return n.contains('data contoh') ||
        n.contains('belum hasil pengukuran') ||
        n.contains('dummy');
  }

    String _riskLabel(String? level) {
    switch (level) {
      case 'low':
        return 'Rendah';
      case 'moderate':
        return 'Sedang';
      case 'high':
        return 'Tinggi';
      default:
        return 'Belum dapat ditentukan';
    }
  }

  Widget _buildInsightCard(CoralAnalysisResult result, bool isDark) {
    final subColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.tealPrimary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Risiko Pesisir: ${_riskLabel(result.riskLevel)}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          if (result.mainStressor != null) ...[
            const SizedBox(height: 4),
            Text('Faktor paling berpengaruh: ${result.mainStressor}',
                style: TextStyle(fontSize: 12, color: subColor)),
          ],
          if (result.riskExplanation != null) ...[
            const SizedBox(height: 8),
            Text(result.riskExplanation!,
                style: TextStyle(fontSize: 13, height: 1.45, color: subColor)),
          ],
          if (result.recommendations.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Rekomendasi',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            for (final r in result.recommendations)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• '),
                    Expanded(
                      child: Text(r,
                          style: TextStyle(fontSize: 13, height: 1.4, color: subColor)),
                    ),
                  ],
                ),
              ),
          ],
          if (result.usesDummyData) ...[
            const SizedBox(height: 10),
            Text(
              'Catatan: indikator lingkungan (suhu, kekeruhan, dll.) masih data contoh, bukan hasil pengukuran.',
              style: TextStyle(
                  fontSize: 11.5, fontStyle: FontStyle.italic, color: subColor),
            ),
          ],
          if (result.aiNote != null &&
              !(result.usesDummyData && _mentionsDummyData(result.aiNote!))) ...[
            const SizedBox(height: 8),
            Text(result.aiNote!, style: TextStyle(fontSize: 12, color: subColor)),
          ],
        ],
      ),
    );
  }

  void _shareResult() {
    final text = 'Hasil Analisis Terumbu Karang EcoGuide AI (Pulau Pari):\n'
        '• Skor Kesehatan: ${widget.result.overallHealth}%\n'
        '• Status: ${widget.result.status}\n'
        '• Tutupan Karang Sehat: ${widget.result.healthyPercentage}%\n'
        '• Pemutihan (Bleaching): ${widget.result.bleachingPercentage}%\n'
        '• Skor Risiko Pesisir: ${widget.result.riskScore?.toStringAsFixed(1) ?? "-"}\n'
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
    final isRemote = result.imagePath.startsWith('http');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hasil Diagnosis Karang',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (!isRemote)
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
                      Text(
                        isRemote ? 'Foto Asli' : 'Peningkatan Kontras (CLAHE)',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!isRemote)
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
                  isRemote
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.network(
                            result.imagePath,
                            height: 240,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 240,
                              color: Colors.black12,
                              alignment: Alignment.center,
                              child: const Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        )
                      : BeforeAfterSlider(
                          imagePath: result.imagePath,
                          enhancedBytes: result.enhancedImage,
                          height: 240,
                        ),
                ],
              ),

              const SizedBox(height: 20),

              // 3. Breakdown Cards (Healthy %, Bleaching %, Dead Coral %, AI Confidence)
              Text(
                'Probabilitas Klasifikasi AI',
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
                      title: 'Probabilitas Sehat',
                      value: '${result.healthyPercentage}%',
                      color: AppColors.riskLow,
                      icon: Icons.eco_rounded,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Probabilitas Bleaching',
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
                      title: 'Skor Risiko Pesisir',
                      value: result.riskScore == null
                          ? '-'
                          : '${result.riskScore!.toStringAsFixed(1)}',
                      color: AppColors.riskCritical,
                      icon: Icons.warning_amber_rounded,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Keyakinan Model',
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
              if (result.riskExplanation != null || result.recommendations.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildInsightCard(result, isDark),
              ],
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
