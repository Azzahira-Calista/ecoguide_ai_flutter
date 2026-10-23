import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/management_recommendation.dart';

class RecommendationCard extends StatelessWidget {
  final ManagementRecommendation recommendation;

  const RecommendationCard({
    super.key,
    required this.recommendation,
  });

  IconData _getActionIcon(String actionType) {
    switch (actionType.toLowerCase()) {
      case 'closure':
        return Icons.block_rounded;
      case 'quota':
        return Icons.pin_drop_rounded;
      case 'rotation':
        return Icons.published_with_changes_rounded;
      case 'guides':
        return Icons.school_rounded;
      default:
        return Icons.verified_user_rounded;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'tinggi':
        return AppColors.riskCritical;
      case 'sedang':
        return AppColors.riskMedium;
      case 'rendah':
        return AppColors.riskLow;
      default:
        return AppColors.tealPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final priorityColor = _getPriorityColor(recommendation.priority);
    final iconData = _getActionIcon(recommendation.actionType);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Action Icon + Priority Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(iconData, color: priorityColor, size: 22),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: priorityColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        recommendation.priority.toLowerCase() == 'tinggi'
                            ? Icons.priority_high_rounded
                            : Icons.schedule_rounded,
                        size: 13,
                        color: priorityColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Prioritas ${recommendation.priority}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: priorityColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Title
            Text(
              recommendation.title,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),

            const SizedBox(height: 6),

            // Description
            Text(
              recommendation.description,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                height: 1.45,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textPrimaryLight.withValues(alpha: 0.8),
              ),
            ),

            const SizedBox(height: 12),

            // Target Zone & Implementation Tag
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceElevatedDark
                    : AppColors.oceanLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: AppColors.oceanBlue,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Target: ${recommendation.targetZone}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.oceanBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
