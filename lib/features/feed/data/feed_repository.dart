import 'package:dio/dio.dart';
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
      throw Exception('Failed to load feed entries: $e');
    }
  }

  Future<FeedEntry> addFeedEntry(FeedEntry entry) async {
    try {
      final response = await apiClient.dio.post(
        '/feed',
        data: entry.toJson(),
      );
      return FeedEntry.fromJson(response.data['data']);
    } catch (e) {
      if (e is DioException && e.response != null) {
         throw Exception(e.response?.data['message'] ?? 'Failed to add feed entry');
      }
      throw Exception('Failed to add feed entry: $e');
    }
  }

  Future<FeedEntry> updateFeedEntry(FeedEntry entry) async {
    try {
      final response = await apiClient.dio.put(
        '/feed/${entry.id}',
        data: entry.toJson(),
      );
      return FeedEntry.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response != null) {
         throw Exception(e.response?.data['message'] ?? 'Failed to update feed entry');
      }
      throw Exception('Failed to update feed entry: $e');
    }
  }

  Future<void> deleteFeedEntry(String id) async {
    try {
      await apiClient.dio.delete('/feed/$id');
    } catch (e) {
      if (e is DioException && e.response != null) {
         throw Exception(e.response?.data['message'] ?? 'Failed to delete feed entry');
      }
      throw Exception('Failed to delete feed entry: $e');
    }
  }
}

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepository(ref.watch(apiClientProvider));
});
