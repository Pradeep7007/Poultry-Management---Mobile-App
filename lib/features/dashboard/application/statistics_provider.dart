import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../batches/application/batch_provider.dart';
import '../../batches/domain/batch_model.dart';
import '../../eggs/application/egg_provider.dart';
import '../../eggs/domain/egg_model.dart';
import '../../feed/application/feed_provider.dart';
import '../../feed/domain/feed_model.dart';
import '../../hens/application/hen_provider.dart';
import '../../hens/domain/hen_model.dart';
import '../../vaccines/application/vaccine_provider.dart';
import '../../vaccines/domain/vaccine_model.dart';

class StatisticsState {
  // Egg Stats
  final int totalEggsProduced;
  final int totalEggsSold;
  final int totalEggsDamaged;
  final int availableEggStock;
  final double totalEggProfit;
  final double totalRevenue;
  final double averageProductionPercentage;

  // Operational Costs
  final double totalMedicineCost;
  final double totalVaccineCost;
  final double totalFeedCost;
  final double totalOperationalCost;
  final double treatmentCostPerHen;

  // Chart Data (Grouped by Month: YYYY-MM)
  final Map<String, Map<String, dynamic>> monthlyData;

  StatisticsState({
    this.totalEggsProduced = 0,
    this.totalEggsSold = 0,
    this.totalEggsDamaged = 0,
    this.availableEggStock = 0,
    this.totalEggProfit = 0.0,
    this.totalRevenue = 0.0,
    this.averageProductionPercentage = 0.0,
    this.totalMedicineCost = 0.0,
    this.totalVaccineCost = 0.0,
    this.totalFeedCost = 0.0,
    this.totalOperationalCost = 0.0,
    this.treatmentCostPerHen = 0.0,
    this.monthlyData = const {},
  });
}

final statisticsProvider = Provider<StatisticsState>((ref) {
  final batches = ref.watch(batchNotifierProvider).value ?? [];
  final eggs = ref.watch(eggNotifierProvider).value ?? [];
  final feeds = ref.watch(feedNotifierProvider).value ?? [];
  final hens = ref.watch(henNotifierProvider).value ?? [];
  final vaccines = ref.watch(vaccineNotifierProvider).value ?? [];

  // 1. Egg Management Statistics Logic
  int totalProduced = eggs.fold(0, (sum, entry) => sum + entry.eggsProduced);
  int totalSold = eggs.fold(0, (sum, entry) => sum + entry.eggsSold);
  int totalDamaged = eggs.fold(0, (sum, entry) => sum + entry.damagedEggs);
  int availableStock = totalProduced - totalSold - totalDamaged;
  double totalProfit = eggs.fold(0.0, (sum, entry) => sum + entry.profit);
  double totalRevenue = eggs.fold(0.0, (sum, entry) => sum + entry.salesAmount);

  double sumProductionPercentages = 0.0;
  for (var egg in eggs) {
    sumProductionPercentages += calculateProductionPercentage(egg.batchName, egg.date, egg.eggsProduced, batches, hens);
  }
  double averageProductionPercentage = eggs.isEmpty ? 0.0 : (sumProductionPercentages / eggs.length);

  // 2. Dashboard KPIs & Operational Costs
  double totalMedicineCost = vaccines.where((v) => v.type == 'Medicine').fold(0.0, (sum, v) => sum + v.cost);
  double totalVaccineCost = vaccines.where((v) => v.type == 'Vaccine').fold(0.0, (sum, v) => sum + v.cost);
  double totalFeedCost = feeds.fold(0.0, (sum, f) => sum + f.feedCost);
  double totalOperationalCost = totalMedicineCost + totalVaccineCost + totalFeedCost;

  // Treatment Cost Per Hen (Based on ACTIVE batch only)
  Batch? activeBatch;
  try {
    activeBatch = batches.firstWhere((b) => b.status == 'Active');
  } catch (e) {
    activeBatch = null;
  }
  
  double treatmentCostPerHen = (activeBatch != null && activeBatch.currentBirdCount > 0)
      ? (totalMedicineCost + totalVaccineCost) / activeBatch.currentBirdCount
      : 0.0;

  // 3. Chart Data Grouping (Monthly: YYYY-MM)
  Map<String, Map<String, dynamic>> monthlyData = {};

  void _addMetric(DateTime date, String key, dynamic value) {
    String monthKey = "\${date.year}-\${date.month.toString().padLeft(2, '0')}";
    monthlyData.putIfAbsent(monthKey, () => {
      'eggsProduced': 0, 'eggSales': 0, 'eggsDamaged': 0, 
      'profit': 0.0, 'revenue': 0.0, 'feedCost': 0.0, 
      'treatmentCost': 0.0, 'mortality': 0
    });
    monthlyData[monthKey]![key] = (monthlyData[monthKey]![key] ?? 0) + value;
  }

  for (var e in eggs) {
    _addMetric(e.date, 'eggsProduced', e.eggsProduced);
    _addMetric(e.date, 'eggSales', e.eggsSold);
    _addMetric(e.date, 'eggsDamaged', e.damagedEggs);
    _addMetric(e.date, 'profit', e.profit);
    _addMetric(e.date, 'revenue', e.salesAmount);
  }
  for (var f in feeds) {
    _addMetric(f.date, 'feedCost', f.feedCost);
  }
  for (var v in vaccines) {
    _addMetric(v.date, 'treatmentCost', v.cost);
  }
  for (var h in hens) {
    _addMetric(h.date, 'mortality', h.deadToday);
  }

  return StatisticsState(
    totalEggsProduced: totalProduced,
    totalEggsSold: totalSold,
    totalEggsDamaged: totalDamaged,
    availableEggStock: availableStock,
    totalEggProfit: totalProfit,
    totalRevenue: totalRevenue,
    averageProductionPercentage: averageProductionPercentage,
    totalMedicineCost: totalMedicineCost,
    totalVaccineCost: totalVaccineCost,
    totalFeedCost: totalFeedCost,
    totalOperationalCost: totalOperationalCost,
    treatmentCostPerHen: treatmentCostPerHen,
    monthlyData: monthlyData,
  );
});

// Helper Function for Production Percentage Calculation
double calculateProductionPercentage(String batchName, DateTime date, int eggsProduced, List<Batch> batches, List<HenDeath> henDeaths) {
  try {
    Batch batch = batches.firstWhere((b) => b.name == batchName);
    List<HenDeath> deathsUpToDate = henDeaths.where((d) => 
      d.batchName == batchName && (d.date.isBefore(date) || d.date.isAtSameMomentAs(date))
    ).toList();
    
    int totalDead = deathsUpToDate.fold(0, (sum, d) => sum + d.deadToday);
    int aliveHensOnDate = batch.initialBirdCount - totalDead;
    if (aliveHensOnDate < 0) aliveHensOnDate = 0;
    
    return aliveHensOnDate > 0 ? (eggsProduced / aliveHensOnDate) * 100 : 0.0;
  } catch (e) {
    return 0.0; // Batch not found
  }
}
