import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/storage/local_storage.dart';
import 'scaffold_with_nav_bar.dart';

import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/batches/presentation/batches_screen.dart';
import '../features/eggs/presentation/eggs_screen.dart';
import '../features/feed/presentation/feed_screen.dart';
import '../features/hens/presentation/hens_screen.dart';
import '../features/more/presentation/more_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final localStorage = ref.watch(localStorageProvider);

  return GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      // Temporarily disabled auth requirement to see UI
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const Scaffold(body: Center(child: Text('Login Page'))),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/batches',
                builder: (context, state) => const BatchesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/eggs',
                builder: (context, state) => const EggsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/feed',
                builder: (context, state) => const FeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/hens',
                builder: (context, state) => const HensScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
