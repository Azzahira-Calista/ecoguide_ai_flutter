import 'package:flutter/material.dart';

class RiskInfo {
  const RiskInfo(this.label, this.color);
  final String label;
  final Color color;
}

RiskInfo riskFromScore(double? s) {
  if (s == null) return const RiskInfo('Belum dapat ditentukan', Colors.grey);
  if (s < 25) return const RiskInfo('Aman', Colors.green);
  if (s < 50) return const RiskInfo('Waspada', Colors.amber);
  if (s < 75) return const RiskInfo('Tinggi', Colors.orange);
  return const RiskInfo('Kritis', Colors.red);
}