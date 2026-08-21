import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/vaccine_repository.dart';
import '../domain/vaccine_model.dart';

class VaccineNotifier extends AsyncNotifier<List<MedicineEntry>> {
  @override
  Future<List<MedicineEntry>> build() async {
    final repo = ref.watch(vaccineRepositoryProvider);
    return repo.getVaccines();
  }
}

final vaccineNotifierProvider = AsyncNotifierProvider<VaccineNotifier, List<MedicineEntry>>(() {
  return VaccineNotifier();
});
