
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ScanErrorBanner extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const ScanErrorBanner({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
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
              Icon(
                Icons.error_outline_rounded,
                color: AppColors.riskCritical,
                size: 20,
              ),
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
              onPressed: onRetry,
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
}
