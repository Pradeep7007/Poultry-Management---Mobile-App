import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../domain/hen_model.dart';

class HenRepository {
  final ApiClient apiClient;

  HenRepository(this.apiClient);

  Future<List<HenDeath>> getHenDeaths() async {
    try {
      final response = await apiClient.dio.get('/hens');
      final data = response.data as List;
      return data.map((json) => HenDeath.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load mortality records: $e');
    }
  }

  Future<HenDeath> addHenDeath(HenDeath entry) async {
    try {
      final response = await apiClient.dio.post(
        '/hens',
        data: entry.toJson(),
      );
      // Backend returns { message, data: { ... }, ... }
      return HenDeath.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      if (e is DioException && e.response != null) {
         throw Exception(e.response?.data['message'] ?? 'Failed to log mortality');
      }
      throw Exception('Failed to log mortality: $e');
    }
  }

  Future<HenDeath> updateHenDeath(HenDeath entry) async {
    try {
      final response = await apiClient.dio.put(
        '/hens/${entry.id}',
        data: entry.toJson(),
      );
      return HenDeath.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response != null) {
         throw Exception(e.response?.data['message'] ?? 'Failed to update mortality');
      }
      throw Exception('Failed to update mortality: $e');
    }
  }

  Future<void> deleteHenDeath(String id) async {
    try {
      await apiClient.dio.delete('/hens/$id');
    } catch (e) {
      if (e is DioException && e.response != null) {
         throw Exception(e.response?.data['message'] ?? 'Failed to delete mortality');
      }
      throw Exception('Failed to delete mortality: $e');
    }
  }
}

final henRepositoryProvider = Provider<HenRepository>((ref) {
  return HenRepository(ref.watch(apiClientProvider));
});
