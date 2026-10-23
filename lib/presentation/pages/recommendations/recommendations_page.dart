import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/map_navigation_provider.dart';
import '../../providers/recommendation_provider.dart';
import '../../widgets/recommendation_card.dart';
import '../../widgets/shimmer_box.dart';
import '../../widgets/spot_card.dart';

class RecommendationsPage extends ConsumerWidget {
  const RecommendationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortedSpotsAsync = ref.watch(sortedSpotsProvider);
    final managementAsync = ref.watch(managementFutureProvider);
    final currentSort = ref.watch(spotSortOptionProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.recommend_rounded, color: AppColors.tealPrimary),
            SizedBox(width: 8),
            Text(
              'Rekomendasi Snorkeling & Tata Kelola',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(spotsFutureProvider);
            ref.invalidate(managementFutureProvider);
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [
              // Governance Principle Tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceElevatedDark
                      : AppColors.oceanLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.shield_moon_outlined,
                      size: 16,
                      color: AppColors.tealPrimary,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Prinsip Konservasi: Cegah – Pantau – Evaluasi – Tingkatkan',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.tealPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Section 1 Header: Lokasi Snorkeling Terbaik
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Lokasi Snorkeling Terbaik',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'Prioritas Karang Sehat',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Direkomendasikan berdasarkan skor kesehatan terumbu dan jarak proteksi dari zona rusak.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),

              const SizedBox(height: 14),

              // Sort Filters (Terbaik, Tersepi, Terdekat)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: SpotSortOption.values.map((option) {
                    final isSelected = currentSort == option;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: isSelected,
                        label: Text(option.label),
                        avatar: Icon(
                          _getSortIcon(option),
                          size: 14,
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                  ? AppColors.aquaAccent
                                  : AppColors.oceanNavy),
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : null,
                        ),
                        selectedColor: isDark
                            ? AppColors.tealPrimary
                            : AppColors.oceanNavy,
                        onSelected: (selected) {
                          if (selected) {
                            ref
                                .read(spotSortOptionProvider.notifier)
                                .setOption(option);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 14),

              // Ranked Spot Cards
              sortedSpotsAsync.when(
                data: (spots) => Column(
                  children: spots.map((spot) {
                    return SpotCard(
                      spot: spot,
                      onTap: () {
                        // Focus on map & switch tab to Peta
                        focusMapLocation(
                          ref,
                          location: spot.coordinates,
                          zoom: 16.0,
                          spotName: spot.name,
                        );
                        context.go('/map');
                      },
                    );
                  }).toList(),
                ),
                loading: () => Column(
                  children: List.generate(
                    3,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: ShimmerBox(
                        width: double.infinity,
                        height: 180,
                        borderRadius: 20,
                      ),
                    ),
                  ),
                ),
                error: (err, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text('Gagal memuat rekomendasi: $err'),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Section 2 Header: Rekomendasi Pengelolaan Tata Kelola
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rekomendasi Tata Kelola',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.coralAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Pemerintah & Pokdarwis',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.coralAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Langkah intervensi konservasi berkala untuk mencegah degradasi terumbu karang di Pulau Pari.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),

              const SizedBox(height: 14),

              // Management Recommendation Cards
              managementAsync.when(
                data: (actions) => Column(
                  children: actions.map((item) {
                    return RecommendationCard(recommendation: item);
                  }).toList(),
                ),
                loading: () => Column(
                  children: List.generate(
                    2,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: ShimmerBox(
                        width: double.infinity,
                        height: 140,
                        borderRadius: 20,
                      ),
                    ),
                  ),
                ),
                error: (err, _) => Center(
                  child: Text('Gagal memuat tata kelola: $err'),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getSortIcon(SpotSortOption option) {
    switch (option) {
      case SpotSortOption.terbaik:
        return Icons.star_rounded;
      case SpotSortOption.tersepi:
        return Icons.people_outline_rounded;
      case SpotSortOption.terdekat:
        return Icons.radar_rounded;
    }
  }
}
