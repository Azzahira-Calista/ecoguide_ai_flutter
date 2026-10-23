import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/map_navigation_provider.dart';
import '../../providers/zone_provider.dart';
import '../../widgets/zone_bottom_sheet.dart';

class RiskMapPage extends ConsumerStatefulWidget {
  const RiskMapPage({super.key});

  @override
  ConsumerState<RiskMapPage> createState() => _RiskMapPageState();
}

class _RiskMapPageState extends ConsumerState<RiskMapPage>
    with SingleTickerProviderStateMixin {
  late final MapController _mapController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _handleFocusTarget(MapFocusTarget target) {
    _mapController.move(target.location, target.zoom);
    if (target.targetZone != null) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          ZoneBottomSheet.show(context, target.targetZone!);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredZonesAsync = ref.watch(filteredZonesProvider);
    final currentFilter = ref.watch(zoneFilterProvider);
    final summary = ref.watch(zoneSummaryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Listen for map focus requests from recommendations page
    ref.listen<MapFocusTarget?>(mapFocusTargetProvider, (prev, next) {
      if (next != null) {
        _handleFocusTarget(next);
        // Clear focus command after consumption
        ref.read(mapFocusTargetProvider.notifier).setTarget(null);
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          // 1. Full Screen Interactive Map
          filteredZonesAsync.when(
            data: (zones) => AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, _) {
                return FlutterMap(
                  mapController: _mapController,
                  options: const MapOptions(
                    initialCenter: AppConstants.pulauPariCenter,
                    initialZoom: AppConstants.initialZoom,
                    minZoom: AppConstants.minZoom,
                    maxZoom: AppConstants.maxZoom,
                  ),
                  children: [
                    // Tile Layer (OpenStreetMap)
                    TileLayer(
                      urlTemplate: AppConstants.osmTileUrl,
                      userAgentPackageName: AppConstants.userAgentPackage,
                    ),

                    // Circle Hazard Radius Layer
                    CircleLayer(
                      circles: zones.map((zone) {
                        final riskLevel = RiskLevel.fromString(zone.riskLevel);
                        final isCritical = riskLevel == RiskLevel.critical;

                        // Subtle pulse radius expansion for critical zones
                        final baseRadius = isCritical ? 260.0 : 200.0;
                        final pulseRadius = isCritical
                            ? baseRadius + (_pulseAnimation.value * 50.0)
                            : baseRadius;
                        final pulseOpacity = isCritical
                            ? 0.35 - (_pulseAnimation.value * 0.15)
                            : 0.25;

                        return CircleMarker(
                          point: zone.coordinates,
                          radius: pulseRadius,
                          useRadiusInMeter: true,
                          color: riskLevel.color.withValues(alpha: pulseOpacity),
                          borderColor: riskLevel.color.withValues(alpha: 0.8),
                          borderStrokeWidth: isCritical ? 2.5 : 1.5,
                        );
                      }).toList(),
                    ),

                    // Marker Layer (Pins on zones)
                    MarkerLayer(
                      markers: zones.map((zone) {
                        final riskLevel = RiskLevel.fromString(zone.riskLevel);
                        return Marker(
                          point: zone.coordinates,
                          width: 46,
                          height: 46,
                          child: GestureDetector(
                            onTap: () {
                              ref.read(selectedZoneProvider.notifier).select(zone);
                              ZoneBottomSheet.show(context, zone);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: riskLevel.color,
                                border: Border.all(color: Colors.white, width: 2.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(
                                riskLevel.icon,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (err, _) => Center(
              child: Text('Gagal memuat peta: $err'),
            ),
          ),

          // 2. Top Summary Card: counts per risk level
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: (isDark ? AppColors.surfaceDark : Colors.white)
                          .withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.waves_rounded,
                                  color: AppColors.tealPrimary,
                                  size: 18,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Peta Risiko Karang Pulau Pari',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.tealPrimary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${summary.total} Zona Terdata',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.tealPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        // Counts row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildSummaryItem('Aman', summary.aman, AppColors.riskLow),
                            _buildSummaryItem('Waspada', summary.waspada, AppColors.riskMedium),
                            _buildSummaryItem('Tinggi', summary.tinggi, AppColors.riskHigh),
                            _buildSummaryItem('Kritis', summary.kritis, AppColors.riskCritical),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 3. Floating Filter Chips (Semua, Aman, Waspada, Bahaya)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Semua', 'Aman', 'Waspada', 'Bahaya'].map((filter) {
                        final isSelected = currentFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: isSelected,
                            showCheckmark: false,
                            label: Text(filter),
                            labelStyle: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : (isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight),
                            ),
                            backgroundColor: (isDark
                                    ? AppColors.surfaceElevatedDark
                                    : Colors.white)
                                .withValues(alpha: 0.92),
                            selectedColor: _getFilterColor(filter),
                            elevation: 2,
                            shadowColor: Colors.black26,
                            onSelected: (val) {
                              ref.read(zoneFilterProvider.notifier).setFilter(filter);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Legend Card (Bottom-Left)
          Positioned(
            left: 16,
            bottom: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.surfaceDark : Colors.white)
                    .withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                  ),
                ],
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Legenda Tingkat Risiko',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  _buildLegendRow(AppColors.riskLow, 'Aman (0-24)'),
                  _buildLegendRow(AppColors.riskMedium, 'Waspada (25-49)'),
                  _buildLegendRow(AppColors.riskHigh, 'Tinggi (50-74)'),
                  _buildLegendRow(AppColors.riskCritical, 'Kritis (75-100)'),
                ],
              ),
            ),
          ),

          // 5. Floating Action Buttons (Bottom-Right: Reset View & Lokasi Saya)
          Positioned(
            right: 16,
            bottom: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Reset View Button
                FloatingActionButton.small(
                  heroTag: 'fab_reset_view',
                  backgroundColor:
                      isDark ? AppColors.surfaceElevatedDark : Colors.white,
                  foregroundColor:
                      isDark ? AppColors.aquaAccent : AppColors.oceanNavy,
                  tooltip: 'Reset Tampilan Peta',
                  onPressed: () {
                    _mapController.move(
                      AppConstants.pulauPariCenter,
                      AppConstants.initialZoom,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Peta dikembalikan ke posisi Pulau Pari'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Icon(Icons.center_focus_strong_rounded),
                ),
                const SizedBox(height: 10),
                // My Location Button (simulated Pulau Pari pier)
                FloatingActionButton.small(
                  heroTag: 'fab_my_location',
                  backgroundColor: AppColors.tealPrimary,
                  foregroundColor: Colors.white,
                  tooltip: 'Lokasi Anda (Dermaga Pari)',
                  onPressed: () {
                    const dermagaLoc = LatLng(-5.8675, 106.6185);
                    _mapController.move(dermagaLoc, 16.0);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Fokus ke Pos Pengamatan Wisata Bahari Pari'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Icon(Icons.my_location_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, int count, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildLegendRow(Color color, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Color _getFilterColor(String filter) {
    switch (filter) {
      case 'Aman':
        return AppColors.riskLow;
      case 'Waspada':
        return AppColors.riskMedium;
      case 'Bahaya':
        return AppColors.riskCritical;
      default:
        return AppColors.oceanNavy;
    }
  }
}
