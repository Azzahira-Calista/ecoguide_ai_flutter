import '../models/zone_model.dart';

class DummyZones {
  DummyZones._();

  static final List<ZoneModel> zones = [
    const ZoneModel(
      id: 'zone-1',
      name: 'Pantai Pasir Perawan Reef',
      lat: -5.8592,
      lng: 106.6215,
      riskIndex: 18,
      riskLevel: 'Aman',
      reasons: [
        'Tutupan karang hidup mencapai 82%',
        'Arus laut tenang dan terlindung laguna',
        'Kepadatan wisatawan dalam batas daya dukung (carrying capacity)',
      ],
      recommendedAction:
          'Zona aman untuk pemula dan edukasi snorkeling ramah lingkungan. Pertahankan batas pelampung pembatas.',
    ),
    const ZoneModel(
      id: 'zone-2',
      name: 'Bintang Rama Lagoon',
      lat: -5.8645,
      lng: 106.6278,
      riskIndex: 24,
      riskLevel: 'Aman',
      reasons: [
        'Struktur karang meja (Acropora) sehat dan lebat',
        'Populasi ikan herbivora penyeimbang alga melimpah',
        'Tingkat sedimentasi rendah',
      ],
      recommendedAction:
          'Dianjurkan untuk kelompok snorkeling berpemandu sertifikasi konservasi.',
    ),
    const ZoneModel(
      id: 'zone-3',
      name: 'Gosong Kresek Shallow Reef',
      lat: -5.8715,
      lng: 106.6190,
      riskIndex: 42,
      riskLevel: 'Waspada',
      reasons: [
        'Gejala pemutihan karang minor (bleaching 12%) akibat fluktuasi suhu permukaan',
        'Sering terjadi injakan fin dari wisatawan saat air surut',
        'Jarak karang sangat dangkal (<1 meter) pada siang hari',
      ],
      recommendedAction:
          'Wajib pengawasan pemandu. Larangan menginjak substrat karang dan batasi durasi snorkeling maksimal 45 menit.',
    ),
    const ZoneModel(
      id: 'zone-4',
      name: 'Bukit Matahari Coral Patch',
      lat: -5.8618,
      lng: 106.6085,
      riskIndex: 48,
      riskLevel: 'Waspada',
      reasons: [
        'Peningkatan populasi mikroalga filamen di permukaan karang cabang',
        'Kepadatan perahu motor lokal mendekati zona batas aman',
        'Ditemukan serpihan sampah anorganik musiman',
      ],
      recommendedAction:
          'Zona penyangga. Edukasi wisatawan untuk tidak menyentuh karang dan pasang tambatan mooring boat baru.',
    ),
    const ZoneModel(
      id: 'zone-5',
      name: 'Dermaga Utama Outer Drop-off',
      lat: -5.8732,
      lng: 106.6120,
      riskIndex: 68,
      riskLevel: 'Tinggi',
      reasons: [
        'Kerusakan mekanis karang patah akibat jangkar kapal tak bertambat',
        'Tutupan karang hidup menurun drastis menjadi 38%',
        'Sedimentasi dari alur lalu lintas perahu wisata',
      ],
      recommendedAction:
          'Hindari aktivitas snorkeling rekreasi. Alihkan wisatawan ke spot utara dan wajibkan tambat tali mooring.',
    ),
    const ZoneModel(
      id: 'zone-6',
      name: 'Tanjung Rengge Coral Slope',
      lat: -5.8690,
      lng: 106.6025,
      riskIndex: 86,
      riskLevel: 'Kritis',
      reasons: [
        'Pemutihan karang masif (coral bleaching >58%) pasca gelombang panas laut',
        'Invasi bioerosi mahkota duri (Acanthaster planci) terdeteksi',
        'Tingkat kematian karang baru tergolong tinggi',
      ],
      recommendedAction:
          'ZONA LARANGAN MASUK SEMENTARA. Penutupan darurat untuk masa pemulihan ekosistem dan intervensi transplantasi karang.',
    ),
    const ZoneModel(
      id: 'zone-7',
      name: 'Karang Lebar Sanctuary Border',
      lat: -5.8560,
      lng: 106.6110,
      riskIndex: 72,
      riskLevel: 'Tinggi',
      reasons: [
        'Rentan hempasan gelombang barat musiman',
        'Tutupan karang mati tertutup alga (Macroalgae) mencapai 46%',
        'Aktivitas kano/kayak tanpa zonasi sering membentur karang',
      ],
      recommendedAction:
          'Pemasangan batas buoy konservasi dan patroli harian polisi air & pemandu lokal.',
    ),
    const ZoneModel(
      id: 'zone-8',
      name: 'Tikus Channel Shelf',
      lat: -5.8755,
      lng: 106.6260,
      riskIndex: 91,
      riskLevel: 'Kritis',
      reasons: [
        'Kerusakan parah akibat tumpukan reruntuhan karang (coral rubble)',
        'Arus kuat berbahaya bagi perenang dan memperlambat rekrutmen larva karang',
        'Kehilangan keanekaragaman hayati ikan karang hingga 65%',
      ],
      recommendedAction:
          'PENGALIHAN TOTAL. Aktivitas manusia dilarang sepenuhnya untuk program rehabilitasi biorock dan restrukturisasi substrat.',
    ),
  ];
}
