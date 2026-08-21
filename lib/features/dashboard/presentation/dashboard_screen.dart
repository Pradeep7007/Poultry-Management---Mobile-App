import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../application/dashboard_provider.dart';
import '../domain/dashboard_model.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/smooth_circular_loader.dart';
import '../../vaccines/application/vaccine_provider.dart';
import '../../batches/application/batch_provider.dart';
import '../application/statistics_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(dashboardNotifierProvider.notifier).refresh(),
          child: dashboardState.when(
            data: (data) => _buildDashboard(context, ref, data),
            loading: () => const SmoothCircularLoader(label: 'Loading dashboard analytics...'),
            error: (error, _) => _buildError(context, ref, error),
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object error) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: AppTheme.spacingM),
            Text(
              'Error loading dashboard: $error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: AppTheme.spacingM),
            ElevatedButton.icon(
              onPressed: () => ref.read(dashboardNotifierProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, WidgetRef ref, DashboardData data) {
    final stats = ref.watch(statisticsProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          children: [
            _buildHeader(context, ref),
            const SizedBox(height: AppTheme.spacingL),
            _buildProductionKPIs(context, stats),
            const SizedBox(height: AppTheme.spacingL),
            _buildCostKPIs(context, stats),
            const SizedBox(height: AppTheme.spacingL),
            _buildActiveBatchTimeline(context, ref),
            const SizedBox(height: AppTheme.spacingL),
            _buildEggChart(context, data.eggTrends),
            const SizedBox(height: AppTheme.spacingL),
            _buildFeedChart(context, data.feedTrends),
            const SizedBox(height: AppTheme.spacingL),
            _buildHenPopulation(context, data.populationOverview),
            const SizedBox(height: AppTheme.spacingL),
            _buildRecentActivities(context, data.recentActivities),
            const SizedBox(height: AppTheme.spacingXl),
          ],
        ),
      ),
    );
  }

  // ... (keep _buildHeader and _buildError as is, but we'll redefine the cards)
  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final dateFormat = DateFormat('EEEE, MMM d');
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, Admin 👋',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingXs),
            Text(
              dateFormat.format(now),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(
                ref.watch(themeModeProvider) == ThemeMode.light
                    ? Icons.dark_mode
                    : Icons.light_mode,
              ),
              onPressed: () {
                ref.read(themeModeProvider.notifier).toggleTheme();
              },
            ),
            const SizedBox(width: AppTheme.spacingS),
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProductionKPIs(BuildContext context, StatisticsState stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Production KPIs', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppTheme.spacingM),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppTheme.spacingS,
              crossAxisSpacing: AppTheme.spacingS,
              childAspectRatio: 1.1,
              children: [
                _buildStatCard(context, 'Total Revenue', AppFormatters.formatCurrency(stats.totalRevenue), Icons.monetization_on, Colors.green),
                _buildStatCard(context, 'Total Profit', AppFormatters.formatCurrency(stats.totalEggProfit), Icons.trending_up, Colors.blue),
                _buildStatCard(context, 'Available Stock', AppFormatters.formatNumber(stats.availableEggStock), Icons.inventory, Colors.orange),
                _buildStatCard(context, 'Avg Prod %', '${stats.averageProductionPercentage.toStringAsFixed(1)}%', Icons.percent, Colors.teal),
                _buildStatCard(context, 'Eggs Produced', AppFormatters.formatNumber(stats.totalEggsProduced), Icons.egg, Colors.amber),
                _buildStatCard(context, 'Total Sold', AppFormatters.formatNumber(stats.totalEggsSold), Icons.shopping_cart, Colors.indigo),
                _buildStatCard(context, 'Damaged', AppFormatters.formatNumber(stats.totalEggsDamaged), Icons.broken_image, Colors.red),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildCostKPIs(BuildContext context, StatisticsState stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Operational Costs', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppTheme.spacingM),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppTheme.spacingS,
              crossAxisSpacing: AppTheme.spacingS,
              childAspectRatio: 1.1,
              children: [
                _buildStatCard(context, 'Total Ops Cost', AppFormatters.formatCurrency(stats.totalOperationalCost), Icons.account_balance_wallet, Colors.redAccent),
                _buildStatCard(context, 'Feed Cost', AppFormatters.formatCurrency(stats.totalFeedCost), Icons.grain, Colors.brown),
                _buildStatCard(context, 'Medicine Cost', AppFormatters.formatCurrency(stats.totalMedicineCost), Icons.medical_services, Colors.purple),
                _buildStatCard(context, 'Vaccine Cost', AppFormatters.formatCurrency(stats.totalVaccineCost), Icons.vaccines, Colors.cyan),
                _buildStatCard(context, 'Treatment/Hen', AppFormatters.formatCurrency(stats.treatmentCostPerHen), Icons.pets, Colors.pink),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildActiveBatchTimeline(BuildContext context, WidgetRef ref) {
    final vaccinesState = ref.watch(vaccineNotifierProvider);
    final batchesState = ref.watch(batchNotifierProvider);
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Active Batch Timeline', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppTheme.spacingM),
            batchesState.when(
              data: (batches) {
                try {
                  final activeBatch = batches.firstWhere((b) => b.status == 'Active');
                  return vaccinesState.when(
                    data: (vaccines) {
                      final batchTreatments = vaccines.where((v) => v.batchName == activeBatch.name).toList()
                        ..sort((a, b) => b.date.compareTo(a.date));
                      
                      if (batchTreatments.isEmpty) return const Text('No treatments recorded for active batch.');
                      
                      return Column(
                        children: batchTreatments.map((treatment) {
                          final daysSinceStart = treatment.date.difference(activeBatch.startDate).inDays;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: treatment.type == 'Vaccine' ? Colors.cyan.shade100 : Colors.purple.shade100,
                              child: Icon(treatment.type == 'Vaccine' ? Icons.vaccines : Icons.medical_services, size: 16),
                            ),
                            title: Text('${treatment.medicineName} (${treatment.type})', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Day $daysSinceStart • Dosage: ${treatment.dosage}'),
                            trailing: Text(AppFormatters.formatCurrency(treatment.cost), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) => const Text('Error loading timeline'),
                  );
                } catch (e) {
                  return const Text('No active batch found.');
                }
              },
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => const Text('Error loading batches'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
        side: BorderSide(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingS),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 24, color: color),
                const SizedBox(width: AppTheme.spacingXs),
                Expanded(
                  child: Text(
                    title,
                    style: AppTheme.statLabelStyle(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: AppTheme.statValueStyle(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEggChart(BuildContext context, List<EggProductionTrend> trends) {
    if (trends.isEmpty) return const SizedBox.shrink();
    
    return _buildChartCard(
      context,
      title: 'Egg Production (Last 7 Days)',
      chart: LineChart(
        LineChartData(
          gridData: FlGridData(show: true, drawVerticalLine: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < trends.length) {
                    return Text(DateFormat('E').format(trends[value.toInt()].date), style: const TextStyle(fontSize: 10));
                  }
                  return const Text('');
                },
              ),
            ),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: trends.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.count.toDouble())).toList(),
              isCurved: true,
              color: Colors.teal,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.teal.withOpacity(0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedChart(BuildContext context, List<FeedConsumptionTrend> trends) {
    if (trends.isEmpty) return const SizedBox.shrink();

    return _buildChartCard(
      context,
      title: 'Feed Consumption (kg)',
      chart: BarChart(
        BarChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < trends.length) {
                    return Text(DateFormat('E').format(trends[value.toInt()].date), style: const TextStyle(fontSize: 10));
                  }
                  return const Text('');
                },
              ),
            ),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: trends.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value.amountKg,
                  color: Colors.brown,
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildChartCard(BuildContext context, {required String title, required Widget chart}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppTheme.spacingL),
            SizedBox(
              height: 200,
              child: chart,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHenPopulation(BuildContext context, HenPopulationOverview pop) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hen Population Overview',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPopStat(context, 'Current', AppFormatters.formatNumber(pop.currentHens), Colors.blue),
                _buildPopStat(context, 'Added', '+${AppFormatters.formatNumber(pop.added)}', Colors.green),
                _buildPopStat(context, 'Mortality', '-${AppFormatters.formatNumber(pop.mortality)}', Colors.red),
                _buildPopStat(context, 'Culled', '-${AppFormatters.formatNumber(pop.culling)}', Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopStat(BuildContext context, String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: AppTheme.statValueStyle(context).copyWith(color: color)),
        const SizedBox(height: 4),
        Text(label, style: AppTheme.statLabelStyle(context).copyWith(fontSize: 12)),
      ],
    );
  }

  Widget _buildRecentActivities(BuildContext context, List<RecentActivity> activities) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activities',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppTheme.spacingM),
            if (activities.isEmpty)
              const Text('No recent activities')
            else
              ...activities.map((act) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(_getIconForType(act.type), size: 16, color: Theme.of(context).colorScheme.primary),
                    ),
                    title: Text(act.description, style: const TextStyle(fontSize: 14)),
                    subtitle: Text(
                      DateFormat('hh:mm a').format(act.timestamp),
                      style: const TextStyle(fontSize: 12),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'egg': return Icons.egg;
      case 'feed': return Icons.grain;
      case 'death': return Icons.warning;
      case 'medicine': return Icons.medical_services;
      case 'worker': return Icons.person;
      default: return Icons.info;
    }
  }
}
