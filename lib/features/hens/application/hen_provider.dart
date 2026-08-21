import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/hen_repository.dart';
import '../domain/hen_model.dart';

class HenNotifier extends AsyncNotifier<List<HenDeath>> {
  String _batchFilter = 'All';

  @override
  Future<List<HenDeath>> build() async {
    return _fetchData();
  }

  Future<List<HenDeath>> _fetchData() async {
    final repository = ref.watch(henRepositoryProvider);
    final allEntries = await repository.getHenDeaths();
    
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

  Future<void> addHenDeath(HenDeath entry) async {
    final repository = ref.read(henRepositoryProvider);
    await repository.addHenDeath(entry);
    await refresh();
  }

  Future<void> updateHenDeath(HenDeath entry) async {
    final repository = ref.read(henRepositoryProvider);
    await repository.updateHenDeath(entry);
    await refresh();
  }

  Future<void> deleteHenDeath(String id) async {
    final repository = ref.read(henRepositoryProvider);
    await repository.deleteHenDeath(id);
    await refresh();
  }
}

final henNotifierProvider = AsyncNotifierProvider<HenNotifier, List<HenDeath>>(() {
  return HenNotifier();
});
