class Batch {
  final String id;
  final String name;
  final DateTime startDate;
  final int initialBirdCount;
  final int currentBirdCount;
  final String status;
  final String location;
  final int ageInDays;
  final int totalEggs;
  final double totalFeedKg;
  final int mortality;

  const Batch({
    required this.id,
    required this.name,
    required this.startDate,
    required this.initialBirdCount,
    required this.currentBirdCount,
    required this.status,
    required this.location,
    required this.ageInDays,
    this.totalEggs = 0,
    this.totalFeedKg = 0.0,
    this.mortality = 0,
  });

  Batch copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    int? initialBirdCount,
    int? currentBirdCount,
    String? status,
    String? location,
    int? ageInDays,
    int? totalEggs,
    double? totalFeedKg,
    int? mortality,
  }) {
    return Batch(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      initialBirdCount: initialBirdCount ?? this.initialBirdCount,
      currentBirdCount: currentBirdCount ?? this.currentBirdCount,
      status: status ?? this.status,
      location: location ?? this.location,
      ageInDays: ageInDays ?? this.ageInDays,
      totalEggs: totalEggs ?? this.totalEggs,
      totalFeedKg: totalFeedKg ?? this.totalFeedKg,
      mortality: mortality ?? this.mortality,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': DateTime.now().add(const Duration(days: 400)).toIso8601String(), // Mock end date
      'startedHens': initialBirdCount,
      'aliveHens': currentBirdCount,
      'status': status,
      'phase': location,
      'enteredBy': 'Admin',
    };
  }

  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : DateTime.now(),
      initialBirdCount: json['startedHens'] ?? 0,
      currentBirdCount: json['aliveHens'] ?? 0,
      status: json['status'] ?? 'Active',
      location: json['phase'] ?? 'Phase 1',
      ageInDays: json['startDate'] != null ? DateTime.now().difference(DateTime.parse(json['startDate'])).inDays : 0,
      totalEggs: 0,
      totalFeedKg: 0.0,
      mortality: (json['startedHens'] ?? 0) - (json['aliveHens'] ?? 0),
    );
  }
}
