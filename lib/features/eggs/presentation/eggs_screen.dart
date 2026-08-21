import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/smooth_circular_loader.dart';
import '../application/egg_provider.dart';
import '../domain/egg_model.dart';
import '../../../core/utils/formatters.dart';
import 'add_edit_egg_screen.dart';
import 'egg_details_screen.dart';

class EggsScreen extends ConsumerStatefulWidget {
  const EggsScreen({super.key});

  @override
  ConsumerState<EggsScreen> createState() => _EggsScreenState();
}

class _EggsScreenState extends ConsumerState<EggsScreen> {
  @override
  Widget build(BuildContext context) {
    final eggsState = ref.watch(eggNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Egg Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditEggScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(eggNotifierProvider.notifier).refresh(),
        child: eggsState.when(
          data: (entries) => _buildContent(entries),
          loading: () => const SmoothCircularLoader(label: 'Loading egg entries...'),
          error: (error, _) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: AppTheme.spacingM),
                  Text(
                    'Error: $error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  ElevatedButton.icon(
                    onPressed: () => ref.read(eggNotifierProvider.notifier).refresh(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(List<EggEntry> entries) {
    if (entries.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 100),
          Center(child: Text('No egg entries found')),
        ],
      );
    }

    final today = DateTime.now();
    final todayEntries = entries.where((e) => e.date.year == today.year && e.date.month == today.month && e.date.day == today.day);
    
    // Weekly
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final weekEntries = entries.where((e) => e.date.isAfter(weekStart.subtract(const Duration(days: 1))) && e.date.isBefore(today.add(const Duration(days: 1))));
    
    // Monthly
    final monthEntries = entries.where((e) => e.date.year == today.year && e.date.month == today.month);

    int todayTotal = todayEntries.fold(0, (sum, e) => sum + e.eggsProduced);
    int weeklyTotal = weekEntries.fold(0, (sum, e) => sum + e.eggsProduced);
    int monthlyTotal = monthEntries.fold(0, (sum, e) => sum + e.eggsProduced);

    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      itemCount: entries.length + 1, // +1 for summary card
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildSummaryCard(todayTotal, weeklyTotal, monthlyTotal);
        }
        final entry = entries[index - 1];
        return Card(
          margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppTheme.spacingM),
            title: Text(
              '${AppFormatters.formatNumber(entry.eggsProduced)} Eggs',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppTheme.spacingS),
                Text('Batch: ${entry.batchName}'),
                Text('Date: ${DateFormat.yMMMd().format(entry.date)}'),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Sold: ${entry.eggsSold}', style: const TextStyle(color: Colors.green)),
                Text('Dmg: ${entry.damagedEggs}', style: const TextStyle(color: Colors.red)),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EggDetailsScreen(entry: entry)),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(int todayTotal, int weeklyTotal, int monthlyTotal) {
    return Card(
      elevation: 2,
      color: Theme.of(context).colorScheme.primaryContainer,
      margin: const EdgeInsets.only(bottom: AppTheme.spacingL),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Text('Today', style: AppTheme.statLabelStyle(context).copyWith(fontSize: 14)),
                     Text(AppFormatters.formatNumber(todayTotal), style: AppTheme.statValueStyle(context).copyWith(fontSize: 24)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                     Text('This Week', style: AppTheme.statLabelStyle(context).copyWith(fontSize: 14)),
                     Text(AppFormatters.formatNumber(weeklyTotal), style: AppTheme.statValueStyle(context).copyWith(fontSize: 24)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                     Text('This Month', style: AppTheme.statLabelStyle(context).copyWith(fontSize: 14)),
                     Text(AppFormatters.formatNumber(monthlyTotal), style: AppTheme.statValueStyle(context).copyWith(fontSize: 24)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    final batchesState = ref.read(eggNotifierProvider).value ?? [];
    final batchNames = batchesState.map((e) => e.batchName).toSet().toList();
    batchNames.insert(0, 'All');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter by Batch'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: batchNames.map((batch) {
                return ListTile(
                  title: Text(batch),
                  onTap: () {
                    ref.read(eggNotifierProvider.notifier).setBatchFilter(batch);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
