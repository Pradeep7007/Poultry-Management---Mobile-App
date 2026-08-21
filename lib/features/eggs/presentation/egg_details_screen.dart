import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../application/egg_provider.dart';
import '../domain/egg_model.dart';
import '../../../core/utils/formatters.dart';
import 'add_edit_egg_screen.dart';

class EggDetailsScreen extends ConsumerWidget {
  final EggEntry entry;

  const EggDetailsScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Egg Entry Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddEditEggScreen(entry: entry)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(context),
            const SizedBox(height: AppTheme.spacingL),
            _buildFinancialsCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Production Details',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: AppTheme.spacingL * 2),
            _buildDetailRow(context, 'Batch Name', entry.batchName),
            _buildDetailRow(context, 'Date', DateFormat.yMMMd().format(entry.date)),
            _buildDetailRow(context, 'Eggs Produced', AppFormatters.formatNumber(entry.eggsProduced)),
            _buildDetailRow(context, 'Eggs Sold', AppFormatters.formatNumber(entry.eggsSold)),
            _buildDetailRow(context, 'Damaged Eggs', AppFormatters.formatNumber(entry.damagedEggs)),
            _buildDetailRow(context, 'Entered By', entry.enteredBy),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Financials',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: AppTheme.spacingL * 2),
            _buildDetailRow(context, 'Price Per Egg', AppFormatters.formatCurrency(entry.eggPrice)),
            _buildDetailRow(context, 'Sales Amount', AppFormatters.formatCurrency(entry.salesAmount)),
            _buildDetailRow(context, 'Total Profit', AppFormatters.formatCurrency(entry.profit)),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(label, style: AppTheme.statLabelStyle(context)),
          Text(value, style: AppTheme.statValueStyle(context).copyWith(fontSize: 18.0)),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: const Text('Are you sure you want to delete this egg entry? This action cannot be undone.'),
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
        await ref.read(eggNotifierProvider.notifier).deleteEggEntry(entry.id);
        if (context.mounted) {
          Navigator.pop(context); // Go back to list
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entry deleted')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
        }
      }
    }
  }
}
