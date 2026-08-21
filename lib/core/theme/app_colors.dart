import 'package:flutter/material.dart';

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color success;
  final Color warning;
  final Color info;
  final Color mutedText;
  final Color inputFill;
  final Color borderColor;
  final Color elevatedSurface;
  
  // Module Colors
  final Color feed;
  final Color feedContainer;
  final Color medicine;
  final Color medicineContainer;
  final Color vaccine;
  final Color vaccineContainer;
  final Color workers;
  final Color workersContainer;
  final Color work;
  final Color workContainer;
  final Color salary;
  final Color salaryContainer;
  final Color reports;
  final Color reportsContainer;
  
  // Eggs and Batches map to Primary/Secondary in ColorScheme, but we can store them here too
  final Color batches;
  final Color batchesContainer;
  final Color eggs;
  final Color eggsContainer;

  const AppColorsExtension({
    required this.success,
    required this.warning,
    required this.info,
    required this.mutedText,
    required this.inputFill,
    required this.borderColor,
    required this.elevatedSurface,
    required this.feed,
    required this.feedContainer,
    required this.medicine,
    required this.medicineContainer,
    required this.vaccine,
    required this.vaccineContainer,
    required this.workers,
    required this.workersContainer,
    required this.work,
    required this.workContainer,
    required this.salary,
    required this.salaryContainer,
    required this.reports,
    required this.reportsContainer,
    required this.batches,
    required this.batchesContainer,
    required this.eggs,
    required this.eggsContainer,
  });

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? mutedText,
    Color? inputFill,
    Color? borderColor,
    Color? elevatedSurface,
    Color? feed,
    Color? feedContainer,
    Color? medicine,
    Color? medicineContainer,
    Color? vaccine,
    Color? vaccineContainer,
    Color? workers,
    Color? workersContainer,
    Color? work,
    Color? workContainer,
    Color? salary,
    Color? salaryContainer,
    Color? reports,
    Color? reportsContainer,
    Color? batches,
    Color? batchesContainer,
    Color? eggs,
    Color? eggsContainer,
  }) {
    return AppColorsExtension(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      mutedText: mutedText ?? this.mutedText,
      inputFill: inputFill ?? this.inputFill,
      borderColor: borderColor ?? this.borderColor,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      feed: feed ?? this.feed,
      feedContainer: feedContainer ?? this.feedContainer,
      medicine: medicine ?? this.medicine,
      medicineContainer: medicineContainer ?? this.medicineContainer,
      vaccine: vaccine ?? this.vaccine,
      vaccineContainer: vaccineContainer ?? this.vaccineContainer,
      workers: workers ?? this.workers,
      workersContainer: workersContainer ?? this.workersContainer,
      work: work ?? this.work,
      workContainer: workContainer ?? this.workContainer,
      salary: salary ?? this.salary,
      salaryContainer: salaryContainer ?? this.salaryContainer,
      reports: reports ?? this.reports,
      reportsContainer: reportsContainer ?? this.reportsContainer,
      batches: batches ?? this.batches,
      batchesContainer: batchesContainer ?? this.batchesContainer,
      eggs: eggs ?? this.eggs,
      eggsContainer: eggsContainer ?? this.eggsContainer,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(covariant ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      feed: Color.lerp(feed, other.feed, t)!,
      feedContainer: Color.lerp(feedContainer, other.feedContainer, t)!,
      medicine: Color.lerp(medicine, other.medicine, t)!,
      medicineContainer: Color.lerp(medicineContainer, other.medicineContainer, t)!,
      vaccine: Color.lerp(vaccine, other.vaccine, t)!,
      vaccineContainer: Color.lerp(vaccineContainer, other.vaccineContainer, t)!,
      workers: Color.lerp(workers, other.workers, t)!,
      workersContainer: Color.lerp(workersContainer, other.workersContainer, t)!,
      work: Color.lerp(work, other.work, t)!,
      workContainer: Color.lerp(workContainer, other.workContainer, t)!,
      salary: Color.lerp(salary, other.salary, t)!,
      salaryContainer: Color.lerp(salaryContainer, other.salaryContainer, t)!,
      reports: Color.lerp(reports, other.reports, t)!,
      reportsContainer: Color.lerp(reportsContainer, other.reportsContainer, t)!,
      batches: Color.lerp(batches, other.batches, t)!,
      batchesContainer: Color.lerp(batchesContainer, other.batchesContainer, t)!,
      eggs: Color.lerp(eggs, other.eggs, t)!,
      eggsContainer: Color.lerp(eggsContainer, other.eggsContainer, t)!,
    );
  }
}

// Light Theme Extension
const lightAppColors = AppColorsExtension(
  success: Color(0xFF2E7D32),
  warning: Color(0xFFEF8C00),
  info: Color(0xFF1565C0),
  mutedText: Color(0xFF6B7280),
  inputFill: Color(0xFFF1F4F2),
  borderColor: Color(0xFFD9E0DA),
  elevatedSurface: Color(0xFFFFFFFF), // Same as surface in light mode usually, or slightly different
  
  feed: Color(0xFF8D6E63),
  feedContainer: Color(0xFFEFEBE9),
  medicine: Color(0xFF1565C0),
  medicineContainer: Color(0xFFE3F2FD),
  vaccine: Color(0xFF6A1B9A),
  vaccineContainer: Color(0xFFF3E5F5),
  workers: Color(0xFF0277BD),
  workersContainer: Color(0xFFE1F5FE),
  work: Color(0xFF00796B),
  workContainer: Color(0xFFE0F2F1),
  salary: Color(0xFF3949AB),
  salaryContainer: Color(0xFFE8EAF6),
  reports: Color(0xFF455A64),
  reportsContainer: Color(0xFFECEFF1),
  
  batches: Color(0xFF2E7D32),
  batchesContainer: Color(0xFFE8F5E9),
  eggs: Color(0xFFF9A825),
  eggsContainer: Color(0xFFFFF8E1),
);

// Dark Theme Extension
const darkAppColors = AppColorsExtension(
  success: Color(0xFF66BB6A),
  warning: Color(0xFFFFB74D),
  info: Color(0xFF64B5F6),
  mutedText: Color(0xFF9AA69E),
  inputFill: Color(0xFF202922),
  borderColor: Color(0xFF354038),
  elevatedSurface: Color(0xFF202A23),
  
  feed: Color(0xFFBCAAA4),
  feedContainer: Color(0xFF342925),
  medicine: Color(0xFF64B5F6),
  medicineContainer: Color(0xFF172F46),
  vaccine: Color(0xFFCE93D8),
  vaccineContainer: Color(0xFF32183D),
  workers: Color(0xFF4FC3F7),
  workersContainer: Color(0xFF153746),
  work: Color(0xFF4DB6AC),
  workContainer: Color(0xFF143A37),
  salary: Color(0xFF9FA8DA),
  salaryContainer: Color(0xFF202747),
  reports: Color(0xFF90A4AE),
  reportsContainer: Color(0xFF252D30),
  
  batches: Color(0xFF66BB6A),
  batchesContainer: Color(0xFF18351F),
  eggs: Color(0xFFFFD54F),
  eggsContainer: Color(0xFF3A3016),
);
