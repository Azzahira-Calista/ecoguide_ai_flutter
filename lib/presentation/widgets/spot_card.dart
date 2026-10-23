import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/spot_recommendation.dart';

class SpotCard extends StatelessWidget {
  final SpotRecommendation spot;
  final VoidCallback onTap;

  const SpotCard({
    super.key,
    required this.spot,
    required this.onTap,
  });

  Color _getCrowdColor(String crowd) {
    switch (crowd.toLowerCase()) {
      case 'rendah':
        return AppColors.riskLow;
      case 'sedang':
        return AppColors.riskMedium;
      case 'ramai':
      case 'tinggi':
        return AppColors.riskHigh;
      default:
        return AppColors.tealPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final crowdColor = _getCrowdColor(spot.crowdLevel);
    final isTopRank = spot.rank == 1;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isTopRank
              ? AppColors.tealPrimary.withValues(alpha: 0.6)
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: isTopRank ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Rank Badge + Spot Name + Suitability Score
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rank Badge
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: isTopRank
                          ? const LinearGradient(
                              colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
                            )
                          : LinearGradient(
                              colors: isDark
                                  ? [Colors.white24, Colors.white10]
                                  : [AppColors.oceanNavy, AppColors.oceanBlue],
                            ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: isTopRank
                          ? [
                              BoxShadow(
                                color: const Color(0xFFFB8500).withValues(alpha: 0.35),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '#${spot.rank}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Name & Distance Tag
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          spot.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.shield_outlined,
                              size: 13,
                              color: AppColors.tealPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${Formatters.formatDistance(spot.distanceFromUnhealthyCoral)} dari karang rusak',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Suitability Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.tealPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.tealPrimary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${spot.suitabilityScore}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.tealPrimary,
                          ),
                        ),
                        const Text(
                          'Kelayakan',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: AppColors.tealPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Health Score Bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Indeks Kesehatan Karang',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                      Text(
                        '${spot.healthScore.toStringAsFixed(1)}% (${CoralHealthStatus.fromHealthScore(spot.healthScore).label})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: CoralHealthStatus.fromHealthScore(spot.healthScore).color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      height: 8,
                      child: Stack(
                        children: [
                          Container(
                            color: isDark
                                ? Colors.white10
                                : Colors.black.withValues(alpha: 0.08),
                          ),
                          FractionallySizedBox(
                            widthFactor: (spot.healthScore / 100.0).clamp(0.0, 1.0),
                            child: Container(
                              color: CoralHealthStatus.fromHealthScore(spot.healthScore).color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Reason
              Text(
                spot.reason,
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

              // Tags Row & Action
              Row(
                children: [
                  // Crowd Chip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: crowdColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: crowdColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.people_alt_outlined, size: 12, color: crowdColor),
                        const SizedBox(width: 4),
                        Text(
                          'Kepadatan ${spot.crowdLevel}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: crowdColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // "Hindari zona karang rusak" tag
                  if (spot.avoidDamagedReefTag)
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.riskLow.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.riskLow.withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.eco_outlined, size: 12, color: AppColors.riskLow),
                            SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Bebas Zona Rusak',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.riskLow,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(width: 8),

                  // Button "Lihat di Peta"
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.aquaAccent.withValues(alpha: 0.15)
                          : AppColors.oceanNavy.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.map_rounded,
                          size: 14,
                          color: isDark ? AppColors.aquaAccent : AppColors.oceanNavy,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Peta',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.aquaAccent : AppColors.oceanNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
