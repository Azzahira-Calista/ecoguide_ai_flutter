import 'package:flutter/material.dart';
import '../../core/utils/formatters.dart';

enum BadgeSize { small, medium, large }

class RiskBadge extends StatelessWidget {
  final String riskLevel;
  final BadgeSize size;
  final bool showFullLabel;

  const RiskBadge({
    super.key,
    required this.riskLevel,
    this.size = BadgeSize.medium,
    this.showFullLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final level = RiskLevel.fromString(riskLevel);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final double iconSize;
    final double fontSize;
    final EdgeInsets padding;
    final double radius;

    switch (size) {
      case BadgeSize.small:
        iconSize = 13.0;
        fontSize = 11.0;
        padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3);
        radius = 8.0;
        break;
      case BadgeSize.medium:
        iconSize = 16.0;
        fontSize = 12.5;
        padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5);
        radius = 10.0;
        break;
      case BadgeSize.large:
        iconSize = 20.0;
        fontSize = 14.5;
        padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8);
        radius = 12.0;
        break;
    }

    final Color effectiveBg = isDark
        ? level.color.withValues(alpha: 0.22)
        : level.bgColor;
    final Color effectiveText = isDark ? level.color : level.color;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: level.color.withValues(alpha: isDark ? 0.45 : 0.35),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            level.icon,
            size: iconSize,
            color: effectiveText,
          ),
          const SizedBox(width: 5),
          Text(
            showFullLabel ? level.fullLabel : level.label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: effectiveText,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
