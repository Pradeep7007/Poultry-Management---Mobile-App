import 'package:dio/dio.dart';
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
      throw Exception('Failed to load batches: $e');
    }
  }

  Future<Batch> addBatch(Batch batch) async {
    try {
      final response = await apiClient.dio.post(
        '/batches',
        data: batch.toJson(),
      );
      // Backend returns { message, data: { ... } }
      return Batch.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to add batch: $e');
    }
  }

  Future<Batch> updateBatch(Batch batch) async {
    try {
      final response = await apiClient.dio.put(
        '/batches/${batch.id}',
        data: batch.toJson(),
      );
      return Batch.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to update batch: $e');
    }
  }

  Future<void> deleteBatch(String id) async {
    try {
      await apiClient.dio.delete('/batches/$id');
    } catch (e) {
      throw Exception('Failed to delete batch: $e');
    }
  }
}

final batchRepositoryProvider = Provider<BatchRepository>((ref) {
  return BatchRepository(ref.watch(apiClientProvider));
});
