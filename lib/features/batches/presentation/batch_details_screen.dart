import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../application/batch_provider.dart';
import '../domain/batch_model.dart';
import 'add_edit_batch_screen.dart';

class BatchDetailsScreen extends ConsumerWidget {
  final Batch batch;

  const BatchDetailsScreen({super.key, required this.batch});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Batch Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddEditBatchScreen(batch: batch)),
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
            _buildStatsCard(context),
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
              batch.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppTheme.spacingS),
            Chip(
              label: Text(batch.status, style: const TextStyle(color: Colors.white)),
              backgroundColor: batch.status == 'Active' ? Colors.green : Colors.grey,
            ),
            const Divider(height: AppTheme.spacingL * 2),
            _buildDetailRow(context, 'Location', batch.location),
            _buildDetailRow(context, 'Start Date', DateFormat.yMMMd().format(batch.startDate)),
            _buildDetailRow(context, 'Age', '${batch.ageInDays} days'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: AppTheme.spacingL * 2),
            _buildDetailRow(context, 'Initial Birds', batch.initialBirdCount.toString()),
            _buildDetailRow(context, 'Current Birds', batch.currentBirdCount.toString()),
            _buildDetailRow(context, 'Mortality', '${batch.mortality} birds'),
            _buildDetailRow(context, 'Total Eggs', NumberFormat.compact().format(batch.totalEggs)),
            _buildDetailRow(context, 'Total Feed', '${batch.totalFeedKg} kg'),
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
          Text(value, style: AppTheme.statValueStyle(context).copyWith(fontSize: 18.0)), // Slightly smaller for list view
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Batch?'),
        content: Text('Are you sure you want to delete ${batch.name}? This action cannot be undone.'),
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
        await ref.read(batchNotifierProvider.notifier).deleteBatch(batch.id);
        if (context.mounted) {
          Navigator.pop(context); // Go back to list
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Batch deleted')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
        }
      }
    }
  }
}
