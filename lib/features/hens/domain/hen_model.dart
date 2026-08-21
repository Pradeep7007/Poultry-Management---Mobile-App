class HenDeath {
  final String id;
  final String batchName;
  final DateTime date;
  final int deadToday;
  final String enteredBy;

  const HenDeath({
    required this.id,
    required this.batchName,
    required this.date,
    required this.deadToday,
    required this.enteredBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': batchName,
      'date': date.toIso8601String(),
      'deadToday': deadToday,
      'enteredBy': enteredBy,
    };
  }

  factory HenDeath.fromJson(Map<String, dynamic> json) {
    return HenDeath(
      id: json['_id'] ?? '',
      batchName: json['name'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      deadToday: json['deadToday'] ?? 0,
      enteredBy: json['enteredBy'] ?? '',
    );
  }
}
