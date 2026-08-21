import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../domain/feed_model.dart';

class FeedRepository {
  final ApiClient apiClient;

  FeedRepository(this.apiClient);

  Future<List<FeedEntry>> getFeedEntries() async {
    try {
      final response = await apiClient.dio.get('/feed');
      final data = response.data as List;
      return data.map((json) => FeedEntry.fromJson(json)).toList();
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to load feed entries from database'));
    }
  }

  Future<FeedEntry> addFeedEntry(FeedEntry entry) async {
    try {
      final response = await apiClient.dio.post(
        '/feed',
        data: entry.toJson(),
      );
      return FeedEntry.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to add feed entry'));
    }
  }

  Future<FeedEntry> updateFeedEntry(FeedEntry entry) async {
    try {
      final response = await apiClient.dio.put(
        '/feed/${entry.id}',
        data: entry.toJson(),
      );
      return FeedEntry.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to update feed entry'));
    }
  }

  Future<void> deleteFeedEntry(String id) async {
    try {
      await apiClient.dio.delete('/feed/$id');
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to delete feed entry'));
    }
  }
}

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepository(ref.watch(apiClientProvider));
});
