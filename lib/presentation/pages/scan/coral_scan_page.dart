import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/scan_provider.dart';
import '../../widgets/primary_button.dart';

class CoralScanPage extends ConsumerStatefulWidget {
  const CoralScanPage({super.key});

  @override
  ConsumerState<CoralScanPage> createState() => _CoralScanPageState();
}

class _CoralScanPageState extends ConsumerState<CoralScanPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _scannerAnimController;
  late Animation<double> _scannerAnimation;

  @override
  void initState() {
    super.initState();
    _scannerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _scannerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _scannerAnimController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _scannerAnimController.dispose();
    super.dispose();
  }

  Future<void> _startAnalysis() async {
    _scannerAnimController.repeat(reverse: true);
    final result = await ref.read(scanProvider.notifier).analyzeImage();
    _scannerAnimController.stop();

    if (result != null && mounted) {
      context.push('/result', extra: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.camera_alt_outlined, color: AppColors.tealPrimary),
            SizedBox(width: 8),
            Text(
              'Pindai Kesehatan Karang',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ],
        ),
        actions: [
          // Tester Toggle for Simulated Error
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
                        ? 'Simulasi kegagalan analisa diaktifkan untuk pengujian.'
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
              // Header description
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
                'Unggah foto terumbu karang saat snorkeling untuk diagnosis tutupan polip & pemutihan otomatis.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),

              const SizedBox(height: 20),

              // Upload or Preview Area
              if (!scanState.hasImage)
                _buildUploadEmptyState(isDark)
              else
                _buildImagePreview(scanState, isDark),

              const SizedBox(height: 18),

              // Error State Banner with Retry
              if (scanState.error != null && !scanState.isAnalyzing)
                _buildErrorBanner(scanState.error!),

              const SizedBox(height: 18),

              // Tips Card
              _buildTipsCard(isDark),

              const SizedBox(height: 24),

              // Primary CTA Button
              PrimaryButton(
                text: scanState.isAnalyzing
                    ? 'Menganalisis Terumbu Karang…'
                    : 'Analisis Sekarang',
                icon: Icons.auto_awesome,
                isLoading: scanState.isAnalyzing,
                onPressed: (!scanState.hasImage || scanState.isAnalyzing)
                    ? null
                    : _startAnalysis,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadEmptyState(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.tealPrimary.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          // Illustration / Icon Group
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.oceanLight,
            ),
            child: const Icon(
              Icons.add_a_photo_outlined,
              size: 38,
              color: AppColors.oceanNavy,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Ambil Foto Terumbu Karang',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Posisikan kamera sejajar dengan koloni karang hidup atau area yang dicurigai mengalami pemutihan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 20),

          // Two Action Buttons: Camera & Gallery
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => ref
                      .read(scanProvider.notifier)
                      .pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: const Text('Ambil Foto'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        isDark ? AppColors.aquaAccent : AppColors.oceanNavy,
                    side: BorderSide(
                      color:
                          isDark ? AppColors.aquaAccent : AppColors.oceanNavy,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => ref
                      .read(scanProvider.notifier)
                      .pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded, size: 18),
                  label: const Text('Pilih Galeri'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.tealPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview(ScanState scanState, bool isDark) {
    final imageFile = File(scanState.imagePath!);
    final bool fileExists = imageFile.existsSync();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Preview Image
            Container(
              height: 250,
              width: double.infinity,
              color: isDark ? AppColors.surfaceElevatedDark : Colors.black12,
              child: fileExists
                  ? Image.file(
                      imageFile,
                      fit: BoxFit.cover,
                      height: 250,
                      width: double.infinity,
                    )
                  : Container(
                      color: AppColors.oceanBlue,
                      child: const Center(
                        child: Icon(
                          Icons.image,
                          size: 64,
                          color: Colors.white38,
                        ),
                      ),
                    ),
            ),

            // Top Control Bar: Ganti & Hapus
            if (!scanState.isAnalyzing)
              Positioned(
                top: 12,
                right: 12,
                child: Row(
                  children: [
                    // Replace button
                    InkWell(
                      onTap: () => ref
                          .read(scanProvider.notifier)
                          .pickImage(ImageSource.gallery),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.sync_rounded,
                                size: 14, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'Ganti',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Delete button
                    InkWell(
                      onTap: () =>
                          ref.read(scanProvider.notifier).removeImage(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Scanning Overlay when Analyzing
            if (scanState.isAnalyzing)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.55),
                  child: AnimatedBuilder(
                    animation: _scannerAnimation,
                    builder: (context, _) {
                      return Stack(
                        children: [
                          // Animated horizontal laser scanning bar
                          Positioned(
                            top: _scannerAnimation.value * (250 - 4),
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    AppColors.aquaAccent,
                                    Colors.white,
                                    AppColors.aquaAccent,
                                    Colors.transparent,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.aquaAccent
                                        .withValues(alpha: 0.8),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Center Status Feedback Card with rotating text
                          Center(
                            child: Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 14),
                              decoration: BoxDecoration(
                                color: AppColors.oceanNavy
                                    .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.aquaAccent
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.8,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          AppColors.aquaAccent),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  AnimatedSwitcher(
                                    duration:
                                        const Duration(milliseconds: 300),
                                    child: Text(
                                      scanState.stageText,
                                      key: ValueKey<String>(scanState.stageText),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String errorMessage) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.riskCritical.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.riskCritical.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.error_outline_rounded,
                  color: AppColors.riskCritical, size: 20),
              SizedBox(width: 8),
              Text(
                'Analisis Gagal',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.riskCritical,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            errorMessage,
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _startAnalysis,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Coba Lagi'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.riskCritical,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceElevatedDark : AppColors.oceanLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 18,
                color: isDark ? AppColors.aquaAccent : AppColors.oceanNavy,
              ),
              const SizedBox(width: 6),
              Text(
                'Tips Pengambilan Foto Terumbu Karang',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.aquaAccent : AppColors.oceanNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildTipItem(
            Icons.wb_sunny_outlined,
            'Pencahayaan Cukup: Ambil foto pada kedalaman dangkal atau saat matahari optimal.',
            isDark,
          ),
          _buildTipItem(
            Icons.straighten_outlined,
            'Jarak Ideal: Posisikan kamera sekitar 30 - 60 cm dari koloni karang.',
            isDark,
          ),
          _buildTipItem(
            Icons.pan_tool_outlined,
            'Etika Konservasi: Jaga daya apung, jangan injak substrat atau sentuh karang.',
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem(IconData icon, String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 15,
            color: isDark ? AppColors.aquaAccent : AppColors.oceanBlue,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textPrimaryLight.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
