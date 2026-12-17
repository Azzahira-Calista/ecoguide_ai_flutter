// lib/services/ecoguide_api.dart
// Dependency: http, (opsional) image_picker
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

// ---------------------------------------------------------------- Error

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);
  final int statusCode; // 0 = gagal konek / timeout
  final String message;

  @override
  String toString() => message;
}

// ---------------------------------------------------------------- Service

class EcoGuideApi {
  EcoGuideApi({String? baseUrl}) : baseUrl = baseUrl ?? defaultBaseUrl;

  /// Android emulator = 10.0.2.2. Override: --dart-define=API_BASE_URL=http://192.168.x.x:8000
  static const defaultBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000');

  final String baseUrl;

  Future<bool> isHealthy() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return false;
      return (jsonDecode(res.body) as Map<String, dynamic>)['model_loaded'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<CoralAnalysis> analyzeCoral({
    required File image,
    double? latitude,
    double? longitude,
    double? seaSurfaceTempC,
    double? turbidityNtu,
    double? sedimentationMgCm2Day,
    double? waterQualityIndex,
    bool includeEnhancedImage = true,
  }) async {
    final request =
        http.MultipartRequest('POST', Uri.parse('$baseUrl/api/v1/analyze/coral'));

    // Nama field HARUS 'image'
    request.files.add(await http.MultipartFile.fromPath('image', image.path));

    void add(String key, Object? value) {
      if (value != null) request.fields[key] = value.toString();
    }

    add('latitude', latitude);
    add('longitude', longitude);
    add('sea_surface_temp_c', seaSurfaceTempC);
    add('turbidity_ntu', turbidityNtu);
    add('sedimentation_mg_cm2_day', sedimentationMgCm2Day);
    add('water_quality_index', waterQualityIndex);
    request.fields['include_enhanced_image'] = includeEnhancedImage.toString();

    http.Response res;
    try {
      // Request pertama bisa lambat (warm-up model + retry Gemini) -> timeout longgar
      final streamed = await request.send().timeout(const Duration(seconds: 90));
      res = await http.Response.fromStream(streamed);
    } on SocketException {
      throw ApiException(0, 'Tidak bisa terhubung ke server. Cek koneksi & alamat API.');
    } on TimeoutException {
      throw ApiException(0, 'Server terlalu lama merespons. Coba lagi.');
    }

    dynamic body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw ApiException(res.statusCode, 'Respons server tidak valid (${res.statusCode}).');
    }

    if (res.statusCode != 200 || body is! Map || body['success'] != true) {
      final detail = body is Map ? body['detail'] : null;
      throw ApiException(
        res.statusCode,
        detail?.toString() ?? 'Terjadi kesalahan (${res.statusCode}).',
      );
    }
    return CoralAnalysis.fromJson(body as Map<String, dynamic>);
  }
}

// ---------------------------------------------------------------- Models

double? _d(Object? v) => (v as num?)?.toDouble();

class CoralAnalysis {
  CoralAnalysis({
    required this.analysisId,
    required this.predictedClass,
    required this.confidence,
    required this.probabilities,
    required this.healthIndexPercent,
    required this.recommendations,
    required this.coastalRisk,
    required this.indicators,
    this.ai,
    this.enhancedImage,
  });

  final String analysisId;
  final String predictedClass; // 'healthy' | 'bleached'
  final double confidence; // 0..1
  final Map<String, double> probabilities;
  final double? healthIndexPercent; // 0..100
  final List<Recommendation> recommendations; // rule-based, selalu ada
  final CoastalRisk coastalRisk;
  final Map<String, CoastalIndicator> indicators;
  final AiInterpretation? ai; // null kalau Gemini gagal / tidak ada key
  final Uint8List? enhancedImage; // JPEG hasil CLAHE -> Image.memory(...)

  bool get isHealthy => predictedClass == 'healthy';

  factory CoralAnalysis.fromJson(Map<String, dynamic> j) {
    final pred = j['prediction'] as Map<String, dynamic>;
    final assess = j['assessment'] as Map<String, dynamic>;
    final b64 = (j['image'] as Map<String, dynamic>)['enhanced_image'] as String?;
    final ai = j['ai_interpretation'] as Map<String, dynamic>?;

    return CoralAnalysis(
      analysisId: j['analysis_id'] as String,
      predictedClass: pred['class'] as String,
      confidence: (pred['confidence'] as num).toDouble(),
      probabilities: (pred['probabilities'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as num).toDouble())),
      healthIndexPercent: _d(assess['health_index_percent']),
      recommendations: ((assess['governance_recommendations'] as List?) ?? [])
          .map((e) => Recommendation.fromJson(e as Map<String, dynamic>))
          .toList(),
      coastalRisk: CoastalRisk.fromJson(j['coastal_risk'] as Map<String, dynamic>),
      indicators: ((j['coastal_indicators'] as Map<String, dynamic>?) ?? {})
          .map((k, v) => MapEntry(k, CoastalIndicator.fromJson(v as Map<String, dynamic>))),
      ai: ai == null ? null : AiInterpretation.fromJson(ai),
      enhancedImage: b64 == null ? null : base64Decode(b64),
    );
  }
}

class Recommendation {
  Recommendation({required this.action, required this.priority, required this.description});
  final String action;
  final String priority; // 'high' | 'medium' | 'low'
  final String description;

  factory Recommendation.fromJson(Map<String, dynamic> j) => Recommendation(
        action: j['action'] as String,
        priority: j['priority'] as String,
        description: j['description'] as String,
      );
}

class CoastalRisk {
  CoastalRisk({
    required this.score,
    required this.level,
    this.mainStressor,
    this.conditionFromImage,
    this.environmentalExposure,
    this.dataSource,
  });

  final double? score; // 0..100, null kalau level == 'undetermined'
  final String level; // 'low' | 'moderate' | 'high' | 'undetermined'
  final String? mainStressor; // key indikator, mis. 'sea_surface_temp_c'
  final double? conditionFromImage;
  final double? environmentalExposure;
  final String? dataSource; // 'user' | 'dummy' | 'mixed' | 'none'

  bool get usesDummyData => dataSource == 'dummy' || dataSource == 'mixed';

  factory CoastalRisk.fromJson(Map<String, dynamic> j) {
    final c = j['components'] as Map<String, dynamic>?;
    return CoastalRisk(
      score: _d(j['score']),
      level: j['level'] as String,
      mainStressor: c?['main_stressor'] as String?,
      conditionFromImage: _d(c?['condition_from_image']),
      environmentalExposure: _d(c?['environmental_exposure']),
      dataSource: j['indicator_data_source'] as String?,
    );
  }
}

class CoastalIndicator {
  CoastalIndicator({required this.value, required this.source});
  final double? value;
  final String source; // 'user' | 'dummy' | 'missing'

  factory CoastalIndicator.fromJson(Map<String, dynamic> j) =>
      CoastalIndicator(value: _d(j['value']), source: j['source'] as String);
}

class AiInterpretation {
  AiInterpretation({
    required this.ringkasanKondisi,
    required this.tingkatRisiko,
    required this.penjelasanRisiko,
    required this.rekomendasiKonservasi,
    required this.catatan,
  });

  final String ringkasanKondisi;
  final String tingkatRisiko; // 'Rendah' | 'Sedang' | 'Tinggi'
  final String penjelasanRisiko;
  final List<String> rekomendasiKonservasi;
  final String catatan; // string kosong kalau tidak ada catatan

  factory AiInterpretation.fromJson(Map<String, dynamic> j) => AiInterpretation(
        ringkasanKondisi: j['ringkasan_kondisi'].toString(),
        tingkatRisiko: j['tingkat_risiko'].toString(),
        penjelasanRisiko: j['penjelasan_risiko'].toString(),
        rekomendasiKonservasi:
            (j['rekomendasi_konservasi'] as List).map((e) => e.toString()).toList(),
        catatan: (j['catatan'] ?? '').toString(),
      );
}

// ---------------------------------------------------------------- Contoh pakai
//
// final api = EcoGuideApi();
//
// final picked = await ImagePicker()
//     .pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
// if (picked == null) return;
//
// try {
//   setState(() => loading = true);
//   final r = await api.analyzeCoral(
//     image: File(picked.path),
//     latitude: -5.86,
//     longitude: 106.61,
//   );
//   // r.predictedClass, r.confidence, r.coastalRisk.score, r.ai?.ringkasanKondisi ...
//   // if (r.enhancedImage != null) Image.memory(r.enhancedImage!)
// } on ApiException catch (e) {
//   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
// } finally {
//   setState(() => loading = false);
// }
