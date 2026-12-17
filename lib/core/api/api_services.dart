import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_constant.dart';
import 'models/analysis_summary.dart';
import 'models/coral_analysis.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);
  final int statusCode; // 0 = gagal konek / timeout
  final String message;
  @override
  String toString() => message;
}

class ApiService {
  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${ApiConstants.baseUrl}$path').replace(queryParameters: query);

  // ---------- helper ----------

  /// Menjalankan request dengan timeout total dan menerjemahkan error jaringan.
  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run().timeout(ApiConstants.timeout);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(0, 'Server terlalu lama merespons. Coba lagi.');
    } on SocketException {
      throw ApiException(0, 'Tidak bisa terhubung ke server. Cek koneksi & URL API.');
    } on HandshakeException {
      throw ApiException(0, 'Koneksi aman ke server gagal. Cek URL API.');
    } on http.ClientException {
      throw ApiException(0, 'Koneksi ke server terputus. Coba lagi.');
    }
  }

  String _friendlyStatus(int code) {
    switch (code) {
      case 502:
      case 503:
      case 504:
      case 530:
        return 'Server sedang tidak aktif atau belum siap. Coba lagi sebentar lagi.';
      case 404:
        return 'Data tidak ditemukan.';
      default:
        return 'Terjadi kesalahan ($code).';
    }
  }

  /// Decode JSON; lempar ApiException kalau status bukan 200.
  /// Cloudflare mengembalikan HTML (bukan JSON) saat tunnel mati, ditangani di sini.
  Map<String, dynamic> _decode(http.Response res) {
    dynamic body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw ApiException(res.statusCode, _friendlyStatus(res.statusCode));
    }

    if (res.statusCode != 200 || body is! Map) {
      final detail = body is Map ? body['detail'] : null;
      throw ApiException(
        res.statusCode,
        detail?.toString() ?? _friendlyStatus(res.statusCode),
      );
    }
    return Map<String, dynamic>.from(body);
  }

  // ---------- endpoint ----------

  Future<bool> isHealthy() async {
    try {
      final res = await http
          .get(_uri(ApiConstants.health))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return false;
      return (jsonDecode(res.body) as Map<String, dynamic>)['model_loaded'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Kalau latitude/longitude tidak lengkap, dipakai lokasi default (Pulau Pari).
  Future<CoralAnalysis> analyzeCoral({
    required File image,
    double? latitude,
    double? longitude,
    double? seaSurfaceTempC,
    double? turbidityNtu,
    double? sedimentationMgCm2Day,
    double? waterQualityIndex,
    bool includeEnhancedImage = true,
  }) {
    return _guard(() async {
      final size = await image.length();
      if (size == 0) throw ApiException(400, 'File gambar kosong.');
      if (size > ApiConstants.maxImageBytes) {
        throw ApiException(413, 'Ukuran gambar maksimal 10 MB.');
      }

      // lat & lon harus berpasangan; kalau salah satu kosong, pakai default keduanya
      final hasLocation = latitude != null && longitude != null;
      final lat = hasLocation ? latitude : ApiConstants.defaultLatitude;
      final lon = hasLocation ? longitude : ApiConstants.defaultLongitude;

      final req = http.MultipartRequest('POST', _uri(ApiConstants.analyzeCoral));

      // Nama field HARUS 'image'
      req.files.add(await http.MultipartFile.fromPath('image', image.path));

      req.fields['latitude'] = lat.toString();
      req.fields['longitude'] = lon.toString();
      req.fields['include_enhanced_image'] = includeEnhancedImage.toString();

      // Indikator opsional; kalau null, backend pakai data dummy
      if (seaSurfaceTempC != null) req.fields['sea_surface_temp_c'] = seaSurfaceTempC.toString();
      if (turbidityNtu != null) req.fields['turbidity_ntu'] = turbidityNtu.toString();
      if (sedimentationMgCm2Day != null) {
        req.fields['sedimentation_mg_cm2_day'] = sedimentationMgCm2Day.toString();
      }
      if (waterQualityIndex != null) req.fields['water_quality_index'] = waterQualityIndex.toString();

      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      return CoralAnalysis.fromJson(_decode(res));
    });
  }

  Future<AnalysisPage> listAnalyses({int limit = 20, int offset = 0}) {
    return _guard(() async {
      final res = await http.get(_uri(ApiConstants.analyses, {
        'limit': limit.toString(),
        'offset': offset.toString(),
      }));
      final body = _decode(res);
      final items = (body['items'] as List? ?? [])
          .map((e) => AnalysisSummary.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return AnalysisPage(items: items, total: (body['total'] as num?)?.toInt() ?? items.length);
    });
  }

  /// Detail satu analisis (bentuknya sama dengan hasil analyzeCoral,
  /// tapi enhanced_image selalu null karena tidak disimpan di server).
  Future<CoralAnalysis> getAnalysis(String id) {
    return _guard(() async {
      final res = await http.get(_uri(ApiConstants.analysisDetail(id)));
      return CoralAnalysis.fromJson(_decode(res));
    });
  }

  Future<void> deleteAnalysis(String id) {
    return _guard(() async {
      final res = await http.delete(_uri(ApiConstants.analysisDetail(id)));
      _decode(res);
    });
  }
}