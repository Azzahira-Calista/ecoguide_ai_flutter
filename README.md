# EcoGuide AI - AI Coral Risk Module

**EcoGuide AI** adalah modul kecerdasan buatan penilaian risiko dan kesehatan terumbu karang dari **EcoGuide**, sebuah *Marine Tourism Governance Platform* untuk mendukung pariwisata snorkeling berkelanjutan di **Pulau Pari, Kepulauan Seribu, DKI Jakarta, Indonesia**.

> **Prinsip Tata Kelola:** *Cegah – Pantau – Evaluasi – Tingkatkan* (*Prevent – Monitor – Evaluate – Improve*)

---

## 🌊 Fitur Utama

1. **Peta Risiko Karang (Coral Risk Map)**
   - Peta interaktif OpenStreetMap terpusat di Pulau Pari (`-5.8667, 106.6167`).
   - Visualisasi radius bahaya zonasi terumbu: **Aman (Hijau)**, **Waspada (Kuning)**, **Tinggi (Oranye)**, dan **Kritis (Merah)** dengan animasi denyut (*subtle pulse*).
   - Chip filter terapung (*Semua, Aman, Waspada, Bahaya*).
   - Kartu ringkasan jumlah zona per tingkat risiko di bagian atas.
   - Kartu legenda dan tombol kendali navigasi (*Reset View* dan *Lokasi Pos Pantau*).
   - *Draggable Bottom Sheet* saat zona disentuh: indeks risiko karang (0-100), faktor penyebab, dan rekomendasi aksi tata kelola.

2. **Pindai Kesehatan Karang (Coral Health Scan)**
   - Antarmuka pengambilan foto ramah pengguna: *Ambil Foto (Kamera)* atau *Pilih dari Galeri*.
   - Pratinjau citra dengan opsi ganti atau hapus foto.
   - Kartu panduan dan etika pemotretan karang bawah laut (*reef-safe ethics*).
   - *Animated scanning HUD overlay* dengan teks tahapan analisis dinamis (*Meningkatkan kualitas gambar…*, *Mendeteksi karang & segmentasi polip…*, *Menghitung indeks kesehatan terumbu…*).
   - Penanganan status error dan tombol coba lagi (disertai sakelar simulasi error untuk pengujian).

3. **Hasil Analisis & Restorasi Citra AI**
   - Indikator melingkar animasi besar untuk persentase kesehatan karang dengan pewarnaan dinamis:
     - `>= 75%`: **Sehat** (Hijau)
     - `50% - 74%`: **Sedang / Waspada** (Kuning)
     - `25% - 49%`: **Rusak** (Oranye)
     - `< 25%`: **Kritis** (Merah)
   - *Before–After Image Slider* interaktif dengan garis pembatas yang dapat digeser (citra asli vs restorasi AI menggunakan matriks filter warna penyeimbang *blue-green haze*).
   - Kartu metrik: Tutupan Sehat (%), Pemutihan / Bleaching (%), Karang Mati / Alga (%), dan Akurasi AI (%).
   - Ringkasan evaluasi ekologis oleh AI.
   - Opsi simpan ke riwayat lokal dan bagikan hasil diagnosis.

4. **Rekomendasi Snorkeling & Tata Kelola**
   - **Lokasi Snorkeling Terbaik**: Daftar spot dengan skor kelayakan, bar kesehatan karang, tingkat kepadatan wisatawan, jarak aman dari zona karang rusak, serta tombol pintas langsung ke peta.
   - **Rekomendasi Tata Kelola Konservasi**: Aksi strategis (*Penutupan Sementara, Kuota Wisatawan, Rotasi Lokasi Snorkeling, Pendampingan Pemandu Konservasi*) berprioritas tinggi dan sedang.
   - Pilihan pengurutan instan: **Terbaik**, **Tersepi**, dan **Terjauh dari Karang Rusak**.

---

## 🛠️ Arsitektur & Struktur Proyek

```text
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart         # Palet warna laut, kontras WCAG AA, light & dark
│   │   ├── app_constants.dart      # Koordinat Pulau Pari, tile OSM
│   │   └── app_typography.dart     # Plus Jakarta Sans & Inter
│   ├── theme/
│   │   └── app_theme.dart          # Konfigurasi ThemeData Material 3
│   └── utils/
│       ├── color_filter_utils.dart # Matriks simulasi restorasi underwater AI
│       └── formatters.dart         # Enums & helper persentase, jarak, risiko
├── data/
│   ├── mock_data/
│   │   ├── dummy_zones.dart        # 8 zona realistis Pulau Pari
│   │   ├── dummy_recommendations.dart # 5 spot snorkeling & 4 aksi tata kelola
│   │   └── dummy_analysis_generator.dart # Generator skor acak 20-95%
│   ├── models/
│   │   ├── zone_model.dart
│   │   ├── coral_analysis_result.dart
│   │   ├── spot_recommendation.dart
│   │   └── management_recommendation.dart
│   └── repositories/
│       ├── zone_repository.dart & mock_zone_repository.dart
│       ├── coral_repository.dart & mock_coral_repository.dart
│       └── recommendation_repository.dart & mock_recommendation_repository.dart
├── presentation/
│   ├── pages/
│   │   ├── main_navigation_shell.dart # Shell navigasi bawah
│   │   ├── map/risk_map_page.dart
│   │   ├── scan/coral_scan_page.dart
│   │   ├── result/analysis_result_page.dart
│   │   └── recommendations/recommendations_page.dart
│   ├── providers/
│   │   ├── repository_providers.dart # Riverpod Dependency Injection
│   │   ├── zone_provider.dart
│   │   ├── scan_provider.dart
│   │   ├── recommendation_provider.dart
│   │   └── map_navigation_provider.dart
│   ├── router/
│   │   └── app_router.dart          # GoRouter konfigurasi StatefulShellRoute
│   └── widgets/
│       ├── before_after_slider.dart # Slider komparasi foto
│       ├── health_gauge.dart        # Gauge kesehatan melingkar & linier
│       ├── primary_button.dart
│       ├── recommendation_card.dart
│       ├── risk_badge.dart
│       ├── shimmer_box.dart
│       ├── spot_card.dart
│       └── zone_bottom_sheet.dart
└── main.dart
```

---

## 🔌 Cara Mengganti Mock Repository ke Real API (Backend)

Seluruh logika UI dan *state management* terisolasi dari sumber data melalui **Repository Pattern** dan diinjeksikan via **Riverpod**.

Ketika API backend siap:
1. Buat kelas implementasi baru yang mengimplementasikan antarmuka abstrak di `lib/data/repositories/`:
   ```dart
   // Contoh: lib/data/repositories/api_coral_repository.dart
   class ApiCoralRepository implements CoralRepository {
     final HttpClient client;
     ApiCoralRepository(this.client);

     @override
     Future<CoralAnalysisResult> analyzeCoralImage(...) async {
       // Panggilan multipart HTTP POST ke backend AI endpoint
     }
     ...
   }
   ```
2. Buka `lib/presentation/providers/repository_providers.dart` dan ganti instance Mock dengan instance API:
   ```dart
   // SEBELUM:
   final coralRepositoryProvider = Provider<CoralRepository>((ref) {
     return MockCoralRepository();
   });

   // SESUDAH:
   final coralRepositoryProvider = Provider<CoralRepository>((ref) {
     return ApiCoralRepository(ref.watch(httpClientProvider));
   });
   ```
3. **Selesai.** Tidak ada satu pun baris kode di lapisan UI atau halaman layar yang perlu diubah.

---

## 🚀 Cara Menjalankan Aplikasi

Pastikan Flutter SDK terpasang di sistem Anda.

1. **Jalankan Aplikasi:**
   ```bash
   flutter run
   ```

2. **Analisis Kode Statis:**
   ```bash
   flutter analyze
   ```
