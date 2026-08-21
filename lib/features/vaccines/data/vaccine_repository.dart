import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../domain/vaccine_model.dart';

class VaccineRepository {
  final ApiClient apiClient;

  VaccineRepository(this.apiClient);

  Future<List<MedicineEntry>> getVaccines() async {
    try {
      final response = await apiClient.dio.get('/vaccines');
      final data = response.data as List;
      return data.map((json) => MedicineEntry.fromJson(json)).toList();
    } catch (e) {
      throw Exception(ApiClient.formatErrorMessage(e, 'Failed to load vaccine records'));
    }
  }
}

final vaccineRepositoryProvider = Provider<VaccineRepository>((ref) {
  return VaccineRepository(ref.watch(apiClientProvider));
});
