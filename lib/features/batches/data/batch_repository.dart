import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../domain/batch_model.dart';

class BatchRepository {
  final ApiClient apiClient;

  BatchRepository(this.apiClient);

  Future<List<Batch>> getBatches() async {
    try {
      final response = await apiClient.dio.get('/batches');
      final data = response.data as List;
      return data.map((json) => Batch.fromJson(json)).toList();
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to load batches from database'));
    }
  }

  Future<Batch> addBatch(Batch batch) async {
    try {
      final response = await apiClient.dio.post(
        '/batches',
        data: batch.toJson(),
      );
      return Batch.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to add batch'));
    }
  }

  Future<Batch> updateBatch(Batch batch) async {
    try {
      final response = await apiClient.dio.put(
        '/batches/${batch.id}',
        data: batch.toJson(),
      );
      return Batch.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to update batch'));
    }
  }

  Future<void> deleteBatch(String id) async {
    try {
      await apiClient.dio.delete('/batches/$id');
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to delete batch'));
    }
  }
}

final batchRepositoryProvider = Provider<BatchRepository>((ref) {
  return BatchRepository(ref.watch(apiClientProvider));
});
