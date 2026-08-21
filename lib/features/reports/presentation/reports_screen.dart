import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

import '../../eggs/application/egg_provider.dart';
import '../../feed/application/feed_provider.dart';
import '../../hens/application/hen_provider.dart';
import '../../vaccines/application/vaccine_provider.dart';

enum DateFilter { today, thisWeek, thisMonth, lastMonth, custom }
enum ChartType { line, bar }

class StatisticOption {
  final String name;
  final bool isCurrency;
  final Color color;
  StatisticOption(this.name, this.isCurrency, this.color);
}

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateFilter _selectedDateFilter = DateFilter.thisMonth;
  ChartType _selectedChartType = ChartType.line;
  DateTimeRange? _customDateRange;

  final List<StatisticOption> _availableStatistics = [
    StatisticOption('Eggs Produced', false, Colors.amber),
    StatisticOption('Eggs Damaged', false, Colors.red),
    StatisticOption('Egg Sales', false, Colors.indigo),
    StatisticOption('Mortality', false, Colors.deepOrange),
    StatisticOption('Revenue', true, Colors.green),
    StatisticOption('Profit', true, Colors.blue),
    StatisticOption('Feed Cost', true, Colors.brown),
    StatisticOption('Treatment Cost', true, Colors.purple),
  ];

  final Set<String> _selectedStatistics = {'Eggs Produced', 'Revenue'};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 800;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: isDesktop 
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 1, child: _buildControls()),
                      Expanded(flex: 2, child: _buildChartsAndSummary()),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(AppTheme.spacingM),
                    children: [
                      _buildControls(),
                      const SizedBox(height: AppTheme.spacingL),
                      _buildChartsAndSummary(),
                    ],
                  ),
            ),
          );
        }
      ),
    );
  }

  Widget _buildControls() {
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Date Range', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppTheme.spacingS),
            Wrap(
              spacing: 8.0,
              children: DateFilter.values.map((filter) {
                return ChoiceChip(
                  label: Text(_getDateFilterLabel(filter)),
                  selected: _selectedDateFilter == filter,
                  onSelected: (selected) async {
                    if (selected) {
                      if (filter == DateFilter.custom) {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() {
                            _customDateRange = picked;
                            _selectedDateFilter = filter;
                          });
                        }
                      } else {
                        setState(() {
                          _selectedDateFilter = filter;
                        });
                      }
                    }
                  },
                );
              }).toList(),
            ),
            if (_selectedDateFilter == DateFilter.custom && _customDateRange != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text('Selected: ${DateFormat.yMMMd().format(_customDateRange!.start)} - ${DateFormat.yMMMd().format(_customDateRange!.end)}'),
              ),
            const Divider(height: AppTheme.spacingXl),

            Text('Chart Type', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppTheme.spacingS),
            Row(
              children: ChartType.values.map((type) {
                return Expanded(
                  child: RadioListTile<ChartType>(
                    title: Text(type == ChartType.line ? 'Line Chart' : 'Bar Chart'),
                    value: type,
                    groupValue: _selectedChartType,
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedChartType = val);
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                );
              }).toList(),
            ),
            const Divider(height: AppTheme.spacingXl),

            Text('Select Statistics', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppTheme.spacingS),
            ..._availableStatistics.map((stat) {
              return CheckboxListTile(
                title: Text(stat.name),
                value: _selectedStatistics.contains(stat.name),
                activeColor: stat.color,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _selectedStatistics.add(stat.name);
                    } else {
                      _selectedStatistics.remove(stat.name);
                    }
                  });
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildChartsAndSummary() {
    if (_selectedStatistics.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppTheme.spacingXl),
          child: Text('Please select at least one statistic to view the report.'),
        ),
      );
    }

    final dateRange = _getEffectiveDateRange();
    
    // Group selected stats by unit to render separate charts if necessary
    final countStats = _availableStatistics.where((s) => !s.isCurrency && _selectedStatistics.contains(s.name)).toList();
    final currencyStats = _availableStatistics.where((s) => s.isCurrency && _selectedStatistics.contains(s.name)).toList();

    return ListView(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
      children: [
        if (countStats.isNotEmpty) _buildChartCard('Count Data', countStats, dateRange),
        if (countStats.isNotEmpty) const SizedBox(height: AppTheme.spacingL),
        if (currencyStats.isNotEmpty) _buildChartCard('Financial Data', currencyStats, dateRange),
        if (currencyStats.isNotEmpty) const SizedBox(height: AppTheme.spacingL),
        _buildSummaryBox(dateRange),
      ],
    );
  }

  Widget _buildChartCard(String title, List<StatisticOption> stats, DateTimeRange dateRange) {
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
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppTheme.spacingL),
            SizedBox(
              height: 300,
              child: _buildDynamicChart(stats, dateRange),
            ),
            const SizedBox(height: AppTheme.spacingM),
            _buildLegend(stats),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(List<StatisticOption> stats) {
    return Wrap(
      spacing: 16.0,
      runSpacing: 8.0,
      children: stats.map((s) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 12, height: 12, color: s.color),
          const SizedBox(width: 4),
          Text(s.name, style: const TextStyle(fontSize: 12)),
        ],
      )).toList(),
    );
  }

  Widget _buildDynamicChart(List<StatisticOption> statsToDisplay, DateTimeRange dateRange) {
    final eggData = ref.watch(eggNotifierProvider).value ?? [];
    final feedData = ref.watch(feedNotifierProvider).value ?? [];
    final henData = ref.watch(henNotifierProvider).value ?? [];
    final vaccineData = ref.watch(vaccineNotifierProvider).value ?? [];

    // Map data by day
    Map<DateTime, Map<String, double>> aggregatedData = {};

    // Initialize all dates in range
    for (int i = 0; i <= dateRange.end.difference(dateRange.start).inDays; i++) {
      final d = dateRange.start.add(Duration(days: i));
      final dateKey = DateTime(d.year, d.month, d.day);
      aggregatedData[dateKey] = {
        for (var stat in _availableStatistics) stat.name: 0.0
      };
    }

    void addData(DateTime date, String key, double value) {
      final dateKey = DateTime(date.year, date.month, date.day);
      if (aggregatedData.containsKey(dateKey)) {
        aggregatedData[dateKey]![key] = (aggregatedData[dateKey]![key] ?? 0.0) + value;
      }
    }

    for (var e in eggData) {
      addData(e.date, 'Eggs Produced', e.eggsProduced.toDouble());
      addData(e.date, 'Eggs Damaged', e.damagedEggs.toDouble());
      addData(e.date, 'Egg Sales', e.eggsSold.toDouble());
      addData(e.date, 'Revenue', e.salesAmount);
      addData(e.date, 'Profit', e.profit);
    }
    for (var f in feedData) {
      addData(f.date, 'Feed Cost', f.feedCost);
    }
    for (var h in henData) {
      addData(h.date, 'Mortality', h.deadToday.toDouble());
    }
    for (var v in vaccineData) {
      addData(v.date, 'Treatment Cost', v.cost);
    }

    final sortedDates = aggregatedData.keys.toList()..sort();
    double maxY = 0;
    
    List<BarChartGroupData> barGroups = [];
    List<LineChartBarData> lineBarsData = statsToDisplay.map((stat) {
      return LineChartBarData(
        spots: [],
        isCurved: true,
        color: stat.color,
        barWidth: 3,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
      );
    }).toList();

    for (int i = 0; i < sortedDates.length; i++) {
      final date = sortedDates[i];
      final dayData = aggregatedData[date]!;
      
      List<BarChartRodData> barRods = [];
      
      for (int sIdx = 0; sIdx < statsToDisplay.length; sIdx++) {
        final statName = statsToDisplay[sIdx].name;
        final val = dayData[statName] ?? 0.0;
        if (val > maxY) maxY = val;
        
        lineBarsData[sIdx].spots.add(FlSpot(i.toDouble(), val));
        
        barRods.add(BarChartRodData(
          toY: val,
          color: statsToDisplay[sIdx].color,
          width: 8,
          borderRadius: BorderRadius.circular(2),
        ));
      }
      
      barGroups.add(BarChartGroupData(x: i, barRods: barRods));
    }

    // Add padding to maxY
    maxY = maxY * 1.2;
    if (maxY == 0) maxY = 10;

    final titlesData = FlTitlesData(
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          getTitlesWidget: (value, meta) {
            return Text(
              NumberFormat.compact().format(value),
              style: const TextStyle(fontSize: 10),
            );
          },
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) {
            final idx = value.toInt();
            if (idx >= 0 && idx < sortedDates.length) {
              if (sortedDates.length > 14 && idx % 3 != 0) return const SizedBox.shrink(); // Prevent overcrowding
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(DateFormat('MM/dd').format(sortedDates[idx]), style: const TextStyle(fontSize: 10)),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    );

    if (_selectedChartType == ChartType.bar) {
      return BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          barGroups: barGroups,
          titlesData: titlesData,
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
        ),
      );
    } else {
      return LineChart(
        LineChartData(
          minX: 0,
          maxX: sortedDates.length.toDouble() - 1,
          minY: 0,
          maxY: maxY,
          lineBarsData: lineBarsData,
          titlesData: titlesData,
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
        ),
      );
    }
  }

  Widget _buildSummaryBox(DateTimeRange dateRange) {
    final eggData = ref.watch(eggNotifierProvider).value ?? [];
    final feedData = ref.watch(feedNotifierProvider).value ?? [];
    final henData = ref.watch(henNotifierProvider).value ?? [];
    final vaccineData = ref.watch(vaccineNotifierProvider).value ?? [];

    Map<String, double> totals = {
      for (var stat in _availableStatistics) stat.name: 0.0
    };

    bool isWithinRange(DateTime date) {
      final d = DateTime(date.year, date.month, date.day);
      final start = DateTime(dateRange.start.year, dateRange.start.month, dateRange.start.day);
      final end = DateTime(dateRange.end.year, dateRange.end.month, dateRange.end.day);
      return d.isAfter(start.subtract(const Duration(days: 1))) && d.isBefore(end.add(const Duration(days: 1)));
    }

    for (var e in eggData.where((e) => isWithinRange(e.date))) {
      totals['Eggs Produced'] = totals['Eggs Produced']! + e.eggsProduced;
      totals['Eggs Damaged'] = totals['Eggs Damaged']! + e.damagedEggs;
      totals['Egg Sales'] = totals['Egg Sales']! + e.eggsSold;
      totals['Revenue'] = totals['Revenue']! + e.salesAmount;
      totals['Profit'] = totals['Profit']! + e.profit;
    }
    for (var f in feedData.where((e) => isWithinRange(e.date))) {
      totals['Feed Cost'] = totals['Feed Cost']! + f.feedCost;
    }
    for (var h in henData.where((e) => isWithinRange(e.date))) {
      totals['Mortality'] = totals['Mortality']! + h.deadToday;
    }
    for (var v in vaccineData.where((e) => isWithinRange(e.date))) {
      totals['Treatment Cost'] = totals['Treatment Cost']! + v.cost;
    }

    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Summary Totals (Selected Range)', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppTheme.spacingM),
            Wrap(
              spacing: 24.0,
              runSpacing: 12.0,
              children: _selectedStatistics.map((statName) {
                final stat = _availableStatistics.firstWhere((s) => s.name == statName);
                final val = totals[statName] ?? 0.0;
                final displayVal = stat.isCurrency ? AppFormatters.formatCurrency(val) : AppFormatters.formatNumber(val);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(statName, style: const TextStyle(fontSize: 12)),
                    Text(displayVal, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: stat.color)),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  String _getDateFilterLabel(DateFilter filter) {
    switch (filter) {
      case DateFilter.today: return 'Today';
      case DateFilter.thisWeek: return 'This Week';
      case DateFilter.thisMonth: return 'This Month';
      case DateFilter.lastMonth: return 'Last Month';
      case DateFilter.custom: return 'Custom';
    }
  }

  DateTimeRange _getEffectiveDateRange() {
    final now = DateTime.now();
    switch (_selectedDateFilter) {
      case DateFilter.today:
        return DateTimeRange(start: now, end: now);
      case DateFilter.thisWeek:
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return DateTimeRange(start: startOfWeek, end: now);
      case DateFilter.thisMonth:
        return DateTimeRange(start: DateTime(now.year, now.month, 1), end: now);
      case DateFilter.lastMonth:
        final lastMonthStart = DateTime(now.year, now.month - 1, 1);
        final lastMonthEnd = DateTime(now.year, now.month, 0);
        return DateTimeRange(start: lastMonthStart, end: lastMonthEnd);
      case DateFilter.custom:
        return _customDateRange ?? DateTimeRange(start: now, end: now);
    }
  }
}
