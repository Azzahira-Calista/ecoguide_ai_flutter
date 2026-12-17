class ApiConstants {
  //ganti dengan URL API yang sesuai
  static const baseUrl = 'https://flexible-toronto-intl-organize.trycloudflare.com';

  static const health = '/health';
  static const analyzeCoral = '/api/v1/analyze/coral';
  static const analyses = '/api/v1/analyses';

  static String analysisDetail(String id) => '/api/v1/analyses/$id';

  static String mediaUrl(String path) => '$baseUrl$path';

  // Lokasi default: Pulau Pari, Kepulauan Seribu (koordinat perkiraan)
  static const defaultLatitude = -5.8667;
  static const defaultLongitude = 106.6167;
  static const defaultLocationName = 'Pulau Pari';

  static const maxImageBytes = 10 * 1024 * 1024; // sama dengan batas backend
  
  static const timeout = Duration(seconds: 90);
}