import 'package:ecoguide_ai/presentation/pages/history/history_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/mock_data/dummy_analysis_generator.dart';
import '../../data/models/coral_analysis_result.dart';
import '../pages/main_navigation_shell.dart';
import '../pages/map/risk_map_page.dart';
import '../pages/recommendations/recommendations_page.dart';
import '../pages/result/analysis_result_page.dart';
import '../pages/scan/coral_scan_page.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/map',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigationShell(navigationShell: navigationShell);
      },
      branches: [
        // Tab 1: Peta Risiko
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/map',
              name: 'map',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: RiskMapPage(),
              ),
            ),
          ],
        ),

        // Tab 2: Scan Karang
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/scan',
              name: 'scan',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: CoralScanPage(),
              ),
            ),
          ],
        ),

        // Tab 3: Rekomendasi
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/recommendations',
              name: 'recommendations',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: RecommendationsPage(),
              ),
            ),
          ],
        ),
      ],
    ),

    // Analysis Result Screen
    GoRoute(
      path: '/result',
      name: 'result',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final result = state.extra is CoralAnalysisResult
            ? state.extra as CoralAnalysisResult
            : DummyAnalysisGenerator.generate(
                imagePath: 'demo_coral.jpg',
                presetHealth: 82.5,
              );
        return AnalysisResultPage(result: result);
      },
    ),

    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryPage(),
    ),
  ],
);
