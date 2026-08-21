import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../domain/dashboard_model.dart';

class DashboardRepository {
  final ApiClient apiClient;

  DashboardRepository(this.apiClient);

  Future<DashboardData> getDashboardData() async {
    try {
      // Mocking API delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Real API call:
      // final response = await apiClient.dio.get('/dashboard/summary');
      // return DashboardData.fromJson(response.data);

      return DashboardData(
        totalBatches: 5,
        totalHens: 2450,
        todayEggs: 1840,
        todayFeedConsumption: 245.5,
        todayMortality: 2,
        pendingVaccinations: 1,
        eggTrends: List.generate(7, (index) => EggProductionTrend(
          date: DateTime.now().subtract(Duration(days: 6 - index)),
          count: 1700 + (index * 50) % 200,
        )),
        feedTrends: List.generate(7, (index) => FeedConsumptionTrend(
          date: DateTime.now().subtract(Duration(days: 6 - index)),
          amountKg: 230 + (index * 10) % 30,
        )),
        populationOverview: const HenPopulationOverview(
          currentHens: 2450,
          mortality: 12,
          culling: 5,
          added: 500,
        ),
        recentActivities: [
          RecentActivity(
            id: '1',
            type: 'egg',
            description: 'Batch A - 500 eggs collected',
            timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
          ),
          RecentActivity(
            id: '2',
            type: 'feed',
            description: '50kg layer feed added to Batch B',
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          ),
          RecentActivity(
            id: '3',
            type: 'death',
            description: '1 mortality reported in Batch C',
            timestamp: DateTime.now().subtract(const Duration(hours: 5)),
          ),
        ],
        alerts: [
          const DashboardAlert(id: 'a1', title: 'Low feed stock for Starter Feed', type: 'warning'),
          const DashboardAlert(id: 'a2', title: 'Upcoming ND vaccination for Batch B', type: 'info'),
        ],
      );
    } catch (e) {
      throw Exception('Failed to load dashboard data: $e');
    }
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(apiClientProvider));
});
