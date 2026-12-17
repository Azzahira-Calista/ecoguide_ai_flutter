import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/server_status_provider.dart';
import '../../widgets/scan/server_status_chip.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/scan_provider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/scan/scan_error_banner.dart';
import '../../widgets/scan/scan_image_preview.dart';
import '../../widgets/scan/scan_tips_card.dart';
import '../../widgets/scan/scan_upload_card.dart';

class CoralScanPage extends ConsumerWidget {
  const CoralScanPage({super.key});

  Future<void> _startAnalysis(WidgetRef ref, BuildContext context) async {
    final result = await ref.read(scanProvider.notifier).analyzeImage();

    if (result != null && context.mounted) {
      context.push('/result', extra: result);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanState = ref.watch(scanProvider);
    final serverStatus = ref.watch(serverStatusProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    // 422 = foto ditolak server karena bukan terumbu karang
    final isNotCoral = scanState.errorStatusCode == 422;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
          
            const Icon(Icons.camera_alt_outlined, color: AppColors.tealPrimary),
            const SizedBox(width: 8),
            const Text(
              'Pindai Kesehatan Karang',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Riwayat Pemindaian',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push('/history'),
          ),
          // Tombol simulasi error hanya muncul di mode debug
          if (kDebugMode)
            IconButton(
              tooltip: scanState.forceFailure
                  ? 'Mode Simulasi Error: AKTIF'
                  : 'Mode Simulasi Error: NONAKTIF',
              icon: Icon(
                scanState.forceFailure
                    ? Icons.bug_report_rounded
                    : Icons.bug_report_outlined,
                color: scanState.forceFailure
                    ? AppColors.riskCritical
                    : (isDark ? Colors.white54 : Colors.black45),
              ),
              onPressed: () {
                ref.read(scanProvider.notifier).toggleForceFailure();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      !scanState.forceFailure
                          ? 'Simulasi kegagalan analisis diaktifkan untuk pengujian.'
                          : 'Simulasi kegagalan dinonaktifkan.',
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'AI Coral Health Assessment',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: isDark ? AppColors.aquaAccent : AppColors.tealPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Unggah foto terumbu karang saat snorkeling untuk mengetahui kondisi karang (sehat atau bleaching) dan skor risiko pesisir.',
                style: TextStyle(fontSize: 14, height: 1.4, color: subColor),
              ),
              const SizedBox(height: 20),

                            Align(
                alignment: Alignment.centerLeft,
                child: ServerStatusChip(
                  status: serverStatus,
                  onTap: () => ref.invalidate(serverStatusProvider),
                ),
              ),
              const SizedBox(height: 14),

              if (!scanState.hasImage)
                ScanUploadCard(
                  isDark: isDark,
                  onPickImage: (source) {
                    ref.read(scanProvider.notifier).pickImage(source);
                  },
                )
              else
                ScanImagePreview(
                  scanState: scanState,
                  onReplace: () {
                    ref
                        .read(scanProvider.notifier)
                        .pickImage(ImageSource.gallery);
                  },
                  onRemove: () {
                    ref.read(scanProvider.notifier).removeImage();
                  },
                ),

              const SizedBox(height: 18),

              if (scanState.error != null && !scanState.isAnalyzing) ...[
                ScanErrorBanner(
                  errorMessage: scanState.error!,
                  // Foto yang ditolak tidak berguna kalau diulang: hapus foto
                  onRetry: isNotCoral
                      ? () => ref.read(scanProvider.notifier).removeImage()
                      : () => _startAnalysis(ref, context),
                ),
                if (isNotCoral)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Pastikan foto menampilkan terumbu karang dengan jelas dan tidak buram, lalu ambil ulang foto.',
                      style: TextStyle(fontSize: 12.5, height: 1.4, color: subColor),
                    ),
                  ),
                const SizedBox(height: 18),
              ],

              ScanTipsCard(isDark: isDark),

              const SizedBox(height: 24),

              PrimaryButton(
                text: scanState.isAnalyzing
                    ? scanState.stageText
                    : 'Analisis Sekarang',
                icon: Icons.auto_awesome,
                isLoading: scanState.isAnalyzing,
                onPressed: (!scanState.hasImage || scanState.isAnalyzing)
                    ? null
                    : () => _startAnalysis(ref, context),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}