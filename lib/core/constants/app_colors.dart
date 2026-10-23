import 'package:flutter/material.dart';

/// App color palette designed for marine conservation & ocean governance.
/// High contrast, WCAG AA compliant, paired with both light and dark themes.
class AppColors {
  AppColors._();

  // Primary: Deep Ocean Blue
  static const Color oceanNavy = Color(0xFF0A2540);
  static const Color oceanBlue = Color(0xFF0F4C5C);
  static const Color oceanLight = Color(0xFFE6F4F7);
  static const Color oceanDark = Color(0xFF061826);

  // Secondary: Teal / Aqua
  static const Color tealPrimary = Color(0xFF0D9488);
  static const Color aquaAccent = Color(0xFF14B8A6);
  static const Color aquaSoft = Color(0xFFCCFBF1);
  static const Color aquaDark = Color(0xFF042F2E);

  // Accent: Coral Reef Orange/Pink
  static const Color coralAccent = Color(0xFFFF6B6B);
  static const Color coralLight = Color(0xFFFFE5E5);
  static const Color coralDeep = Color(0xFFE04848);

  // Semantic Risk Levels (Prevent – Monitor – Evaluate – Improve)
  // Low Risk (Aman / Sehat)
  static const Color riskLow = Color(0xFF10B981);
  static const Color riskLowBg = Color(0xFFD1FAE5);
  static const Color riskLowDark = Color(0xFF065F46);

  // Medium Risk (Sedang / Waspada)
  static const Color riskMedium = Color(0xFFF59E0B);
  static const Color riskMediumBg = Color(0xFFFEF3C7);
  static const Color riskMediumDark = Color(0xFF92400E);

  // High Risk (Tinggi / Rentan)
  static const Color riskHigh = Color(0xFFF97316);
  static const Color riskHighBg = Color(0xFFFFEDD5);
  static const Color riskHighDark = Color(0xFF9A3412);

  // Critical Risk (Kritis / Bahaya)
  static const Color riskCritical = Color(0xFFEF4444);
  static const Color riskCriticalBg = Color(0xFFFEE2E2);
  static const Color riskCriticalDark = Color(0xFF991B1B);

  // Neutrals - Light Theme
  static const Color bgLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color dividerLight = Color(0xFFEEF2F6);

  // Neutrals - Dark Theme
  static const Color bgDark = Color(0xFF08121E);
  static const Color surfaceDark = Color(0xFF0F1E30);
  static const Color surfaceElevatedDark = Color(0xFF172B44);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color borderDark = Color(0xFF1E293B);
  static const Color dividerDark = Color(0xFF1E293B);

  // Shimmer colors
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF8FAFC);
  static const Color shimmerBaseDark = Color(0xFF172B44);
  static const Color shimmerHighlightDark = Color(0xFF233E60);
}
