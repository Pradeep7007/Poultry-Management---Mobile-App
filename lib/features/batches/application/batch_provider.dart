import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/batch_repository.dart';
import '../domain/batch_model.dart';

class BatchNotifier extends AsyncNotifier<List<Batch>> {
  String _searchQuery = '';
  String _statusFilter = 'All';

  @override
  Future<List<Batch>> build() async {
    return _fetchData();
  }

  Future<List<Batch>> _fetchData() async {
    final repository = ref.watch(batchRepositoryProvider);
    final allBatches = await repository.getBatches();
    
    // Apply filters locally for now
    return allBatches.where((b) {
      final matchesSearch = b.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                            b.location.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _statusFilter == 'All' || b.status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _refreshLocally();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    _refreshLocally();
  }

  Future<void> _refreshLocally() async {
    state = const AsyncValue.loading();
    try {
      final data = await _fetchData();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    await _refreshLocally();
  }

  Future<void> addBatch(Batch batch) async {
    try {
      final repository = ref.read(batchRepositoryProvider);
      await repository.addBatch(batch);
      await refresh();
    } catch (e) {
      throw Exception('Failed to add batch: $e');
    }
  }

  Future<void> updateBatch(Batch batch) async {
    try {
      final repository = ref.read(batchRepositoryProvider);
      await repository.updateBatch(batch);
      await refresh();
    } catch (e) {
      throw Exception('Failed to update batch: $e');
    }
  }

  Future<void> deleteBatch(String id) async {
    try {
      final repository = ref.read(batchRepositoryProvider);
      await repository.deleteBatch(id);
      await refresh();
    } catch (e) {
      throw Exception('Failed to delete batch: $e');
    }
  }
}

final batchNotifierProvider = AsyncNotifierProvider<BatchNotifier, List<Batch>>(() {
  return BatchNotifier();
});
