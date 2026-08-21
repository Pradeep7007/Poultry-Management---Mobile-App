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
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to load mortality records from database'));
    }
  }

  Future<HenDeath> addHenDeath(HenDeath entry) async {
    try {
      final response = await apiClient.dio.post(
        '/hens',
        data: entry.toJson(),
      );
      return HenDeath.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to log mortality'));
    }
  }

  Future<HenDeath> updateHenDeath(HenDeath entry) async {
    try {
      final response = await apiClient.dio.put(
        '/hens/${entry.id}',
        data: entry.toJson(),
      );
      return HenDeath.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to update mortality'));
    }
  }

  Future<void> deleteHenDeath(String id) async {
    try {
      await apiClient.dio.delete('/hens/$id');
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to delete mortality'));
    }
  }
}

final henRepositoryProvider = Provider<HenRepository>((ref) {
  return HenRepository(ref.watch(apiClientProvider));
});
