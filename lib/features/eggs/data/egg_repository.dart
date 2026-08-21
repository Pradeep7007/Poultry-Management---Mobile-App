import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../domain/egg_model.dart';

class EggRepository {
  final ApiClient apiClient;

  EggRepository(this.apiClient);

  Future<List<EggEntry>> getEggEntries() async {
    try {
      final response = await apiClient.dio.get('/eggs');
      final data = response.data as List;
      return data.map((json) => EggEntry.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load egg entries: $e');
    }
  }

  Future<EggEntry> addEggEntry(EggEntry entry) async {
    try {
      final response = await apiClient.dio.post(
        '/eggs',
        data: entry.toJson(),
      );
      return EggEntry.fromJson(response.data['data']);
    } catch (e) {
      if (e is DioException && e.response != null) {
         throw Exception(e.response?.data['message'] ?? 'Failed to add egg entry');
      }
      throw Exception('Failed to add egg entry: $e');
    }
  }

  Future<EggEntry> updateEggEntry(EggEntry entry) async {
    try {
      final response = await apiClient.dio.put(
        '/eggs/${entry.id}',
        data: entry.toJson(),
      );
      // The backend update returns the updated entry directly, not under 'data' key
      return EggEntry.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response != null) {
         throw Exception(e.response?.data['message'] ?? 'Failed to update egg entry');
      }
      throw Exception('Failed to update egg entry: $e');
    }
  }

  Future<void> deleteEggEntry(String id) async {
    try {
      await apiClient.dio.delete('/eggs/$id');
    } catch (e) {
      if (e is DioException && e.response != null) {
         throw Exception(e.response?.data['message'] ?? 'Failed to delete egg entry');
      }
      throw Exception('Failed to delete egg entry: $e');
    }
  }
}

final eggRepositoryProvider = Provider<EggRepository>((ref) {
  return EggRepository(ref.watch(apiClientProvider));
});
