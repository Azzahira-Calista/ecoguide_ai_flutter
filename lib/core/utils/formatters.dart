import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

enum RiskLevel {
  low('Aman', 'Risiko Rendah', AppColors.riskLow, AppColors.riskLowBg, Icons.verified_user_rounded),
  medium('Waspada', 'Risiko Sedang', AppColors.riskMedium, AppColors.riskMediumBg, Icons.warning_amber_rounded),
  high('Tinggi', 'Risiko Tinggi', AppColors.riskHigh, AppColors.riskHighBg, Icons.report_problem_rounded),
  critical('Kritis', 'Risiko Kritis', AppColors.riskCritical, AppColors.riskCriticalBg, Icons.dangerous_rounded);

  final String label;
  final String fullLabel;
  final Color color;
  final Color bgColor;
  final IconData icon;

  const RiskLevel(this.label, this.fullLabel, this.color, this.bgColor, this.icon);

  static RiskLevel fromString(String? value) {
    if (value == null) return RiskLevel.low;
    switch (value.toLowerCase().trim()) {
      case 'aman':
      case 'low':
      case 'rendah':
        return RiskLevel.low;
      case 'waspada':
      case 'medium':
      case 'sedang':
        return RiskLevel.medium;
      case 'tinggi':
      case 'high':
      case 'rentan':
        return RiskLevel.high;
      case 'kritis':
      case 'critical':
      case 'bahaya':
        return RiskLevel.critical;
      default:
        return RiskLevel.low;
    }
  }

  static RiskLevel fromRiskIndex(int index) {
    if (index >= 75) return RiskLevel.critical;
    if (index >= 50) return RiskLevel.high;
    if (index >= 25) return RiskLevel.medium;
    return RiskLevel.low;
  }
}

enum CoralHealthStatus {
  healthy('Sehat', AppColors.riskLow, Icons.eco_rounded),
  moderate('Sedang', AppColors.riskMedium, Icons.health_and_safety_outlined),
  damaged('Rusak', AppColors.riskHigh, Icons.warning_amber_rounded),
  critical('Kritis', AppColors.riskCritical, Icons.dangerous_outlined);

  final String label;
  final Color color;
  final IconData icon;

  const CoralHealthStatus(this.label, this.color, this.icon);

  static CoralHealthStatus fromHealthScore(double score) {
    if (score >= 75) return CoralHealthStatus.healthy;
    if (score >= 50) return CoralHealthStatus.moderate;
    if (score >= 25) return CoralHealthStatus.damaged;
    return CoralHealthStatus.critical;
  }
}

class Formatters {
  Formatters._();

  static String formatPercent(double value) {
    return '${value.toStringAsFixed(1)}%';
  }

  static String formatDistance(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
    return '${meters.toInt()} m';
  }
}
