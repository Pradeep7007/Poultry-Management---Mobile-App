import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/dashboard_repository.dart';
import '../domain/dashboard_model.dart';

import '../../batches/data/batch_repository.dart';
import '../../eggs/data/egg_repository.dart';
import '../../feed/data/feed_repository.dart';
import '../../hens/data/hen_repository.dart';

class DashboardNotifier extends AsyncNotifier<DashboardData> {
  @override
  Future<DashboardData> build() async {
    return _fetchData();
  }

  Future<DashboardData> _fetchData() async {
    final batchRepo = ref.watch(batchRepositoryProvider);
    final eggRepo = ref.watch(eggRepositoryProvider);
    final feedRepo = ref.watch(feedRepositoryProvider);
    final henRepo = ref.watch(henRepositoryProvider);

    final batches = await batchRepo.getBatches();
    final eggs = await eggRepo.getEggEntries();
    final feeds = await feedRepo.getFeedEntries();
    final hens = await henRepo.getHenDeaths();

    int totalBatches = batches.length;
    int totalHens = batches.fold(0, (sum, b) => sum + b.currentBirdCount);
    
    final today = DateTime.now();
    
    int todayEggs = eggs
        .where((e) => e.date.year == today.year && e.date.month == today.month && e.date.day == today.day)
        .fold(0, (sum, e) => sum + e.eggsProduced);
        
    double todayFeed = feeds
        .where((e) => e.date.year == today.year && e.date.month == today.month && e.date.day == today.day)
        .fold(0.0, (sum, e) => sum + e.feedWeight);
        
    int todayMortality = hens
        .where((e) => e.date.year == today.year && e.date.month == today.month && e.date.day == today.day)
        .fold(0, (sum, e) => sum + e.deadToday);

    return DashboardData(
      totalBatches: totalBatches,
      totalHens: totalHens,
      todayEggs: todayEggs,
      todayFeedConsumption: todayFeed,
      todayMortality: todayMortality,
      pendingVaccinations: 0,
      eggTrends: [],
      feedTrends: [],
      populationOverview: HenPopulationOverview(
        currentHens: totalHens,
        mortality: hens.fold(0, (sum, h) => sum + h.deadToday),
        culling: 0,
        added: batches.fold(0, (sum, b) => sum + b.initialBirdCount),
      ),
      recentActivities: [],
      alerts: [],
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final data = await _fetchData();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final dashboardNotifierProvider = AsyncNotifierProvider<DashboardNotifier, DashboardData>(() {
  return DashboardNotifier();
});
