import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/dashboard_repository.dart';
import '../domain/dashboard_model.dart';

import '../../batches/data/batch_repository.dart';
import '../../eggs/data/egg_repository.dart';
import '../../feed/data/feed_repository.dart';
import '../../hens/data/hen_repository.dart';
import '../../vaccines/data/vaccine_repository.dart';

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
    final vaccineRepo = ref.watch(vaccineRepositoryProvider);

    final batches = await batchRepo.getBatches();
    final eggs = await eggRepo.getEggEntries();
    final feeds = await feedRepo.getFeedEntries();
    final hens = await henRepo.getHenDeaths();
    final vaccines = await vaccineRepo.getVaccines();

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

    // Build real 7-day egg trends from database
    final last7Days = List.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      return DateTime(d.year, d.month, d.day);
    });

    final eggTrends = last7Days.map((d) {
      final count = eggs
          .where((e) => e.date.year == d.year && e.date.month == d.month && e.date.day == d.day)
          .fold(0, (sum, e) => sum + e.eggsProduced);
      return EggProductionTrend(date: d, count: count);
    }).toList();

    final feedTrends = last7Days.map((d) {
      final amountKg = feeds
          .where((e) => e.date.year == d.year && e.date.month == d.month && e.date.day == d.day)
          .fold(0.0, (sum, e) => sum + e.feedWeight);
      return FeedConsumptionTrend(date: d, amountKg: amountKg);
    }).toList();

    // Calculate pending vaccinations from real database records (e.g. treatments due today or past)
    int pendingVaccinations = vaccines.where((v) => v.type == 'Vaccine' && v.date.isBefore(today.add(const Duration(days: 1)))).length;

    // Build real recent activity timeline from database
    List<RecentActivity> activities = [];
    for (var e in eggs) {
      activities.add(RecentActivity(
        id: e.id,
        type: 'egg',
        description: 'Recorded ${e.eggsProduced} eggs produced (${e.batchName})',
        timestamp: e.date,
      ));
    }
    for (var f in feeds) {
      activities.add(RecentActivity(
        id: f.id,
        type: 'feed',
        description: 'Recorded ${f.feedWeight} kg feed consumed (${f.batchName})',
        timestamp: f.date,
      ));
    }
    for (var h in hens) {
      activities.add(RecentActivity(
        id: h.id,
        type: 'death',
        description: 'Recorded ${h.deadToday} hen mortality (${h.batchName})',
        timestamp: h.date,
      ));
    }
    for (var v in vaccines) {
      activities.add(RecentActivity(
        id: v.id,
        type: 'medicine',
        description: 'Administered ${v.medicineName} (${v.type})',
        timestamp: v.date,
      ));
    }
    activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    if (activities.length > 5) {
      activities = activities.sublist(0, 5);
    }

    return DashboardData(
      totalBatches: totalBatches,
      totalHens: totalHens,
      todayEggs: todayEggs,
      todayFeedConsumption: todayFeed,
      todayMortality: todayMortality,
      pendingVaccinations: pendingVaccinations,
      eggTrends: eggTrends,
      feedTrends: feedTrends,
      populationOverview: HenPopulationOverview(
        currentHens: totalHens,
        mortality: hens.fold(0, (sum, h) => sum + h.deadToday),
        culling: 0,
        added: batches.fold(0, (sum, b) => sum + b.initialBirdCount),
      ),
      recentActivities: activities,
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
