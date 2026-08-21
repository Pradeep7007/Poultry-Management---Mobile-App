import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/feed_repository.dart';
import '../domain/feed_model.dart';

class FeedNotifier extends AsyncNotifier<List<FeedEntry>> {
  String _batchFilter = 'All';

  @override
  Future<List<FeedEntry>> build() async {
    return _fetchData();
  }

  Future<List<FeedEntry>> _fetchData() async {
    final repository = ref.watch(feedRepositoryProvider);
    final allEntries = await repository.getFeedEntries();
    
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

  Future<void> addFeedEntry(FeedEntry entry) async {
    final repository = ref.read(feedRepositoryProvider);
    await repository.addFeedEntry(entry);
    await refresh();
  }

  Future<void> updateFeedEntry(FeedEntry entry) async {
    final repository = ref.read(feedRepositoryProvider);
    await repository.updateFeedEntry(entry);
    await refresh();
  }

  Future<void> deleteFeedEntry(String id) async {
    final repository = ref.read(feedRepositoryProvider);
    await repository.deleteFeedEntry(id);
    await refresh();
  }
}

final feedNotifierProvider = AsyncNotifierProvider<FeedNotifier, List<FeedEntry>>(() {
  return FeedNotifier();
});
