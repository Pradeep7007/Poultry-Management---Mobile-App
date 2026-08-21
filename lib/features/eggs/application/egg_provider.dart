import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/egg_repository.dart';
import '../domain/egg_model.dart';

class EggNotifier extends AsyncNotifier<List<EggEntry>> {
  String _batchFilter = 'All';

  @override
  Future<List<EggEntry>> build() async {
    return _fetchData();
  }

  Future<List<EggEntry>> _fetchData() async {
    final repository = ref.watch(eggRepositoryProvider);
    final allEntries = await repository.getEggEntries();
    
    if (_batchFilter == 'All') return allEntries;
    return allEntries.where((e) => e.batchName == _batchFilter).toList();
  }

  void setBatchFilter(String batchName) {
    _batchFilter = batchName;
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

  Future<void> addEggEntry(EggEntry entry) async {
    final repository = ref.read(eggRepositoryProvider);
    await repository.addEggEntry(entry);
    await refresh();
  }

  Future<void> updateEggEntry(EggEntry entry) async {
    final repository = ref.read(eggRepositoryProvider);
    await repository.updateEggEntry(entry);
    await refresh();
  }

  Future<void> deleteEggEntry(String id) async {
    final repository = ref.read(eggRepositoryProvider);
    await repository.deleteEggEntry(id);
    await refresh();
  }
}

final eggNotifierProvider = AsyncNotifierProvider<EggNotifier, List<EggEntry>>(() {
  return EggNotifier();
});
