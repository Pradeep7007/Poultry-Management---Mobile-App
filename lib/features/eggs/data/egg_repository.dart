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
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to load egg entries from database'));
    }
  }

  Future<EggEntry> addEggEntry(EggEntry entry) async {
    try {
      final response = await apiClient.dio.post(
        '/eggs',
        data: entry.toJson(),
      );
      return EggEntry.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to add egg entry'));
    }
  }

  Future<EggEntry> updateEggEntry(EggEntry entry) async {
    try {
      final response = await apiClient.dio.put(
        '/eggs/${entry.id}',
        data: entry.toJson(),
      );
      return EggEntry.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to update egg entry'));
    }
  }

  Future<void> deleteEggEntry(String id) async {
    try {
      await apiClient.dio.delete('/eggs/$id');
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to delete egg entry'));
    }
  }
}

final eggRepositoryProvider = Provider<EggRepository>((ref) {
  return EggRepository(ref.watch(apiClientProvider));
});
