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
  success: Color(0xFF10B981), // Emerald 500
  warning: Color(0xFFF59E0B), // Amber 500
  info: Color(0xFF3B82F6), // Blue 500
  mutedText: Color(0xFF64748B), // Slate 500
  inputFill: Color(0xFFF1F5F9), // Slate 100
  borderColor: Color(0xFFE2E8F0), // Slate 200
  elevatedSurface: Color(0xFFFFFFFF),
  
  feed: Color(0xFFD97706), // Amber 600
  feedContainer: Color(0xFFFEF3C7), // Amber 100
  medicine: Color(0xFF2563EB), // Blue 600
  medicineContainer: Color(0xFFDBEAFE), // Blue 100
  vaccine: Color(0xFF7C3AED), // Violet 600
  vaccineContainer: Color(0xFFEDE9FE), // Violet 100
  workers: Color(0xFF0D9488), // Teal 600
  workersContainer: Color(0xFFCCFBF1), // Teal 100
  work: Color(0xFF059669), // Emerald 600
  workContainer: Color(0xFFD1FAE5), // Emerald 100
  salary: Color(0xFF4F46E5), // Indigo 600
  salaryContainer: Color(0xFFE0E7FF), // Indigo 100
  reports: Color(0xFF475569), // Slate 600
  reportsContainer: Color(0xFFF1F5F9), // Slate 100
  
  batches: Color(0xFF4F46E5), // Indigo 600
  batchesContainer: Color(0xFFE0E7FF), // Indigo 100
  eggs: Color(0xFFF97316), // Orange 500
  eggsContainer: Color(0xFFFFEDD5), // Orange 100
);

// Dark Theme Extension
const darkAppColors = AppColorsExtension(
  success: Color(0xFF34D399), // Emerald 400
  warning: Color(0xFFFBBF24), // Amber 400
  info: Color(0xFF60A5FA), // Blue 400
  mutedText: Color(0xFF94A3B8), // Slate 400
  inputFill: Color(0xFF1E293B), // Slate 800
  borderColor: Color(0xFF334155), // Slate 700
  elevatedSurface: Color(0xFF1E293B),
  
  feed: Color(0xFFFBBF24), // Amber 400
  feedContainer: Color(0xFF78350F), // Amber 900
  medicine: Color(0xFF60A5FA), // Blue 400
  medicineContainer: Color(0xFF1E3A8A), // Blue 900
  vaccine: Color(0xFFA78BFA), // Violet 400
  vaccineContainer: Color(0xFF4C1D95), // Violet 900
  workers: Color(0xFF2DD4BF), // Teal 400
  workersContainer: Color(0xFF134E4A), // Teal 900
  work: Color(0xFF34D399), // Emerald 400
  workContainer: Color(0xFF064E3B), // Emerald 900
  salary: Color(0xFF818CF8), // Indigo 400
  salaryContainer: Color(0xFF312E81), // Indigo 900
  reports: Color(0xFF94A3B8), // Slate 400
  reportsContainer: Color(0xFF0F172A), // Slate 900
  
  batches: Color(0xFF818CF8), // Indigo 400
  batchesContainer: Color(0xFF312E81), // Indigo 900
  eggs: Color(0xFFFB923C), // Orange 400
  eggsContainer: Color(0xFF7C2D12), // Orange 900
);
