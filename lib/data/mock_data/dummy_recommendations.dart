import '../models/spot_recommendation.dart';
import '../models/management_recommendation.dart';

class DummyRecommendations {
  DummyRecommendations._();

  static final List<SpotRecommendation> spots = [
    const SpotRecommendation(
      id: 'spot-1',
      rank: 1,
      name: 'Laguna Bintang Rama Reef',
      healthScore: 92.5,
      crowdLevel: 'Rendah',
      suitabilityScore: 96,
      reason:
          'Kondisi terumbu karang meja sangat prima dengan visibilitas air jernih 15+ meter. Berada jauh dari zona stres lingkungan.',
      distanceFromUnhealthyCoral: 1450.0, // 1.45 km
      lat: -5.8645,
      lng: 106.6278,
      avoidDamagedReefTag: true,
    ),
    const SpotRecommendation(
      id: 'spot-2',
      rank: 2,
      name: 'Pasir Perawan Utara Coral Garden',
      healthScore: 86.0,
      crowdLevel: 'Sedang',
      suitabilityScore: 89,
      reason:
          'Struktur karang lunak dan anemon beragam dengan koloni ikan badut aktif. Arus sangat ramah untuk snorkeling keluarga.',
      distanceFromUnhealthyCoral: 980.0,
      lat: -5.8592,
      lng: 106.6215,
      avoidDamagedReefTag: true,
    ),
    const SpotRecommendation(
      id: 'spot-3',
      rank: 3,
      name: 'Barat Daya Pari Outer Reef',
      healthScore: 78.4,
      crowdLevel: 'Rendah',
      suitabilityScore: 82,
      reason:
          'Barier karang alami yang kokoh. Jarak aman lebih dari 800m dari zona pemutihan Tanjung Rengge.',
      distanceFromUnhealthyCoral: 820.0,
      lat: -5.8670,
      lng: 106.6110,
      avoidDamagedReefTag: true,
    ),
    const SpotRecommendation(
      id: 'spot-4',
      rank: 4,
      name: 'Gosong Kresek Timur',
      healthScore: 68.0,
      crowdLevel: 'Ramai',
      suitabilityScore: 71,
      reason:
          'Karang cukup variatif namun mendekati area waspada. Wajib patuhi pemandu dan jangan gunakan fin injak dasar karang.',
      distanceFromUnhealthyCoral: 340.0,
      lat: -5.8715,
      lng: 106.6190,
      avoidDamagedReefTag: true,
    ),
    const SpotRecommendation(
      id: 'spot-5',
      rank: 5,
      name: 'Bukit Matahari Snorkel Corner',
      healthScore: 62.5,
      crowdLevel: 'Sedang',
      suitabilityScore: 65,
      reason:
          'Spot santai dekat pantai. Dianjurkan hanya saat pasang naik untuk menghindari kontak tubuh dengan karang dangkal.',
      distanceFromUnhealthyCoral: 520.0,
      lat: -5.8618,
      lng: 106.6085,
      avoidDamagedReefTag: true,
    ),
  ];

  static final List<ManagementRecommendation> managementActions = [
    const ManagementRecommendation(
      id: 'mgmt-1',
      title: 'Penutupan Sementara Zona Tanjung Rengge',
      description:
          'Moratorium aktivitas snorkeling dan perahu wisata selama 30 hari untuk memberi kesempatan fase pemulihan polip karang.',
      priority: 'Tinggi',
      actionType: 'closure',
      targetZone: 'Tanjung Rengge Coral Slope',
      implementationDetail:
          'Pemasangan perimeter pelampung peringatan merah & sosialisasi kepada asosiasi perahu nelayan.',
    ),
    const ManagementRecommendation(
      id: 'mgmt-2',
      title: 'Pembatasan Kuota Wisatawan Harian',
      description:
          'Terapkan batas daya dukung (carrying capacity) maksimal 40 snorkeler per sesi di Gosong Kresek untuk mencegah injakan karang dangkal.',
      priority: 'Tinggi',
      actionType: 'quota',
      targetZone: 'Gosong Kresek & Pasir Perawan',
      implementationDetail:
          'Sistem tiket kuota digital di dermaga Pulau Pari sebelum keberangkatan kapal lokal.',
    ),
    const ManagementRecommendation(
      id: 'mgmt-3',
      title: 'Rotasi Lokasi Snorkeling Terjadwal',
      description:
          'Pindahkan titik pemberhentian perahu wisata setiap 2 minggu antara Bintang Rama dan Pasir Perawan Utara untuk mendistribusikan jejak ekologis.',
      priority: 'Sedang',
      actionType: 'rotation',
      targetZone: 'Seluruh Laguna Pulau Pari',
      implementationDetail:
          'Jadwal mingguan dipantau oleh pengelola Pokdarwis (Kelompok Sadar Wisata) Pulau Pari.',
    ),
    const ManagementRecommendation(
      id: 'mgmt-4',
      title: 'Wajib Pendampingan Pemandu Bersertifikat Konservasi',
      description:
          'Rasio wajib 1 pemandu tersertifikasi ramah karang untuk setiap 5 wisatawan snorkeling pemula.',
      priority: 'Sedang',
      actionType: 'guides',
      targetZone: 'Seluruh Wilayah Perairan Pari',
      implementationDetail:
          'Pelatihan teknik Eco-Snorkeling (larangan feeding ikan, larangan berdiri di karang, pemakaian sunscreen reef-safe).',
    ),
  ];
}
