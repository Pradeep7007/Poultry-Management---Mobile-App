import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/smooth_circular_loader.dart';
import '../application/batch_provider.dart';
import '../domain/batch_model.dart';
import '../../../core/utils/formatters.dart';
import 'batch_details_screen.dart';
import 'add_edit_batch_screen.dart';

class BatchesScreen extends ConsumerStatefulWidget {
  const BatchesScreen({super.key});

  @override
  ConsumerState<BatchesScreen> createState() => _BatchesScreenState();
}

class _BatchesScreenState extends ConsumerState<BatchesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final batchesState = ref.watch(batchNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Batches'),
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
            MaterialPageRoute(builder: (_) => const AddEditBatchScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search batches...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(batchNotifierProvider.notifier).setSearchQuery('');
                  },
                ),
              ),
              onChanged: (val) {
                ref.read(batchNotifierProvider.notifier).setSearchQuery(val);
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(batchNotifierProvider.notifier).refresh(),
              child: batchesState.when(
                data: (batches) => _buildList(batches),
                loading: () => const SmoothCircularLoader(label: 'Loading batches...'),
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
                          onPressed: () => ref.read(batchNotifierProvider.notifier).refresh(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Batch> batches) {
    if (batches.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 100),
          Center(child: Text('No batches found')),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      itemCount: batches.length,
      itemBuilder: (context, index) {
        final batch = batches[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppTheme.spacingM),
            title: Text(
              batch.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppTheme.spacingS),
                Text('Location: ${batch.location}'),
                Text('Birds: ${AppFormatters.formatNumber(batch.currentBirdCount)} / ${AppFormatters.formatNumber(batch.initialBirdCount)}'),
                Text('Age: ${batch.ageInDays} days'),
              ],
            ),
            trailing: Chip(
              label: Text(
                batch.status,
                style: TextStyle(
                  color: batch.status == 'Active' ? Colors.white : Colors.black,
                  fontSize: 12,
                ),
              ),
              backgroundColor: batch.status == 'Active' ? Colors.green : Colors.grey.shade300,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BatchDetailsScreen(batch: batch)),
              );
            },
          ),
        );
      },
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter by Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['All', 'Active', 'Completed'].map((status) {
              return ListTile(
                title: Text(status),
                onTap: () {
                  ref.read(batchNotifierProvider.notifier).setStatusFilter(status);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
