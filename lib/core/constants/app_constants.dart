import 'package:latlong2/latlong.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'EcoGuide AI';
  static const String appTagline =
      'Platform Tata Kelola Wisata Bahari & Risiko Karang';
  static const String appLocation = 'Pulau Pari, Kepulauan Seribu';
  static const String appPrinciple = 'Cegah - Pantau - Evaluasi - Tingkatkan';

  // Pulau Pari coordinates
  static const LatLng pulauPariCenter = LatLng(-5.8667, 106.6167);
  static const double initialZoom = 14.5;
  static const double minZoom = 12.0;
  static const double maxZoom = 18.0;

  // OSM Tile URL
  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String userAgentPackage = 'id.ecoguide.ai.pulaupari';

  // Risk Level Keys
  static const String riskAman = 'Aman';
  static const String riskWaspada = 'Waspada';
  static const String riskTinggi = 'Tinggi';
  static const String riskKritis = 'Kritis';
}
