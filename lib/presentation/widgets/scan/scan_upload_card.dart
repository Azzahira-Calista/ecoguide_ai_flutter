
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';

class ScanUploadCard extends StatelessWidget {
  final ValueChanged<ImageSource> onPickImage;
  final bool isDark;
  

  const ScanUploadCard({
    super.key,
    required this.onPickImage,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    const buttonSize = Size.fromHeight(48);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 12);
    const buttonText = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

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
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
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
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onPickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: const Text('Ambil Foto'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.tealPrimary,
                    side: const BorderSide(color: AppColors.tealPrimary),
                    minimumSize: buttonSize,
                    padding: buttonPadding,
                    shape: buttonShape,
                    textStyle: buttonText,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => onPickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded, size: 18),
                  label: const Text('Pilih Galeri'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.tealPrimary,
                    foregroundColor: Colors.white,
                    minimumSize: buttonSize,
                    padding: buttonPadding,
                    shape: buttonShape,
                    textStyle: buttonText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
