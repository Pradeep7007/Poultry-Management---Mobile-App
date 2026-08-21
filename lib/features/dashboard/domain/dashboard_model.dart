class DashboardData {
  final int totalBatches;
  final int totalHens;
  final int todayEggs;
  final double todayFeedConsumption;
  final int todayMortality;
  final int pendingVaccinations;
  final List<EggProductionTrend> eggTrends;
  final List<FeedConsumptionTrend> feedTrends;
  final HenPopulationOverview populationOverview;
  final List<RecentActivity> recentActivities;
  final List<DashboardAlert> alerts;

  const DashboardData({
    this.totalBatches = 0,
    this.totalHens = 0,
    this.todayEggs = 0,
    this.todayFeedConsumption = 0.0,
    this.todayMortality = 0,
    this.pendingVaccinations = 0,
    this.eggTrends = const [],
    this.feedTrends = const [],
    this.populationOverview = const HenPopulationOverview(currentHens: 0, mortality: 0, culling: 0, added: 0),
    this.recentActivities = const [],
    this.alerts = const [],
  });
}

class EggProductionTrend {
  final DateTime date;
  final int count;

  const EggProductionTrend({
    required this.date,
    required this.count,
  });
}

class FeedConsumptionTrend {
  final DateTime date;
  final double amountKg;

  const FeedConsumptionTrend({
    required this.date,
    required this.amountKg,
  });
}

class HenPopulationOverview {
  final int currentHens;
  final int mortality;
  final int culling;
  final int added;

  const HenPopulationOverview({
    required this.currentHens,
    required this.mortality,
    required this.culling,
    required this.added,
  });
}

class RecentActivity {
  final String id;
  final String type; // egg, feed, death, medicine, worker
  final String description;
  final DateTime timestamp;

  const RecentActivity({
    required this.id,
    required this.type,
    required this.description,
    required this.timestamp,
  });
}

class DashboardAlert {
  final String id;
  final String title;
  final String type; // warning, info, error

  const DashboardAlert({
    required this.id,
    required this.title,
    required this.type,
  });
}
