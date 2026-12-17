import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';

class ServerStatusChip extends StatelessWidget {
  const ServerStatusChip({super.key, required this.status, required this.onTap});

  final AsyncValue<bool> status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const offline = (
      'Server offline · ketuk untuk coba lagi',
      AppColors.riskCritical,
      Icons.cloud_off_rounded
    );

    final (label, color, icon) = status.when(
      loading: () => (
        'Menghubungkan ke server…',
        Colors.orange,
        Icons.sync_rounded
      ),
      error: (_, __) => offline,
      data: (ok) => ok
          ? ('Server online', AppColors.riskLow, Icons.cloud_done_rounded)
          : offline,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}