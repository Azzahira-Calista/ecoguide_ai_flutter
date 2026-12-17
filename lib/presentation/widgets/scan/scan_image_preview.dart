
import 'dart:io';
import 'package:ecoguide_ai/presentation/providers/scan_provider.dart';
import 'package:flutter/material.dart';
import 'scan_scanning_overlay.dart';

import '../../../core/constants/app_colors.dart';


class ScanImagePreview extends StatelessWidget {
  final ScanState scanState;
  final VoidCallback onReplace;
  final VoidCallback onRemove;

  const ScanImagePreview({
    super.key,
    required this.scanState,
    required this.onReplace,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final imageFile = File(scanState.imagePath!);
    final fileExists = imageFile.existsSync();
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
            Container(
              height: 250,
              width: double.infinity,
              color: isDark
                  ? AppColors.surfaceElevatedDark
                  : Colors.black12,
              child: fileExists
                  ? Image.file(
                      imageFile,
                      fit: BoxFit.cover,
                      height: 250,
                      width: double.infinity,
                    )
                  : const Center(
                      child: Icon(
                        Icons.image,
                        size: 64,
                        color: Colors.white38,
                      ),
                    ),
            ),

            if (!scanState.isAnalyzing)
              Positioned(
                top: 12,
                right: 12,
                child: Row(
                  children: [
                    InkWell(
                      onTap: onReplace,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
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
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onRemove,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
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

            if (scanState.isAnalyzing)
              ScanScanningOverlay(
                stageText: scanState.stageText,
              ),
          ],
        ),
      ),
    );
  }
}
