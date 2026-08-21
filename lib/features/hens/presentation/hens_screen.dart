import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/smooth_circular_loader.dart';
import '../application/hen_provider.dart';
import '../domain/hen_model.dart';
import '../../../core/utils/formatters.dart';
import 'add_edit_hen_screen.dart';

class HensScreen extends ConsumerStatefulWidget {
  const HensScreen({super.key});

  @override
  ConsumerState<HensScreen> createState() => _HensScreenState();
}

class _HensScreenState extends ConsumerState<HensScreen> {
  @override
  Widget build(BuildContext context) {
    final henState = ref.watch(henNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mortality Log'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red.shade400,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditHenScreen()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(henNotifierProvider.notifier).refresh(),
        child: henState.when(
          data: (entries) => _buildContent(entries),
          loading: () => const SmoothCircularLoader(label: 'Loading mortality log...'),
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
                    onPressed: () => ref.read(henNotifierProvider.notifier).refresh(),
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

  Widget _buildContent(List<HenDeath> entries) {
    if (entries.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 100),
          Center(child: Text('No mortality records found')),
        ],
      );
    }

    final today = DateTime.now();
    final todayEntries = entries.where((e) => e.date.year == today.year && e.date.month == today.month && e.date.day == today.day);
    final monthEntries = entries.where((e) => e.date.year == today.year && e.date.month == today.month);

    int todayTotal = todayEntries.fold(0, (sum, e) => sum + e.deadToday);
    int monthlyTotal = monthEntries.fold(0, (sum, e) => sum + e.deadToday);

    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      itemCount: entries.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildSummaryCard(todayTotal, monthlyTotal);
        }
        final entry = entries[index - 1];
        return Card(
          margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.red.shade100,
              child: const Icon(Icons.pets, color: Colors.red),
            ),
            title: Text(
              '${AppFormatters.formatNumber(entry.deadToday)} Deaths',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text('Batch: ${entry.batchName}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(DateFormat.MMMd().format(entry.date), style: const TextStyle(color: Colors.grey)),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: () => _confirmDelete(context, entry),
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddEditHenScreen(entry: entry)),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(int todayTotal, int monthlyTotal) {
    return Card(
      elevation: 2,
      color: Colors.red.shade50,
      margin: const EdgeInsets.only(bottom: AppTheme.spacingL),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                 Text('Today', style: AppTheme.statLabelStyle(context).copyWith(fontSize: 14, color: Colors.red.shade900)),
                 Text(AppFormatters.formatNumber(todayTotal), style: AppTheme.statValueStyle(context).copyWith(fontSize: 24, color: Colors.red.shade900)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                 Text('This Month', style: AppTheme.statLabelStyle(context).copyWith(fontSize: 14, color: Colors.red.shade900)),
                 Text(AppFormatters.formatNumber(monthlyTotal), style: AppTheme.statValueStyle(context).copyWith(fontSize: 24, color: Colors.red.shade900)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, HenDeath entry) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Record?'),
        content: const Text('Are you sure you want to delete this mortality record?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        await ref.read(henNotifierProvider.notifier).deleteHenDeath(entry.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Record deleted')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
        }
      }
    }
  }

  void _showFilterDialog() {
    final state = ref.read(henNotifierProvider).value ?? [];
    final batchNames = state.map((e) => e.batchName).toSet().toList();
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
                    ref.read(henNotifierProvider.notifier).setBatchFilter(batch);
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
