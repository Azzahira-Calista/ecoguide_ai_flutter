
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ScanTipsCard extends StatelessWidget {
  final bool isDark;

  const ScanTipsCard({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceElevatedDark
            : AppColors.oceanLight,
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
                color: isDark
                    ? AppColors.aquaAccent
                    : AppColors.oceanNavy,
              ),
              const SizedBox(width: 6),
              Text(
                'Tips Pengambilan Foto Terumbu Karang',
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
          const SizedBox(height: 10),
          _buildTip(
            Icons.wb_sunny_outlined,
            'Pencahayaan Cukup: Ambil foto pada kedalaman dangkal atau saat matahari optimal.',
          ),
          _buildTip(
            Icons.straighten_outlined,
            'Jarak Ideal: Posisikan kamera sekitar 30 - 60 cm dari koloni karang.',
          ),
          _buildTip(
            Icons.pan_tool_outlined,
            'Etika Konservasi: Jaga daya apung, jangan injak substrat atau sentuh karang.',
          ),
        ],
      ),
    );
  }

  Widget _buildTip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 15,
            color: isDark
                ? AppColors.aquaAccent
                : AppColors.oceanBlue,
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
