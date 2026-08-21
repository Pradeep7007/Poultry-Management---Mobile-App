class FeedEntry {
  final String id;
  final String batchName;
  final DateTime date;
  final double feedWeight;
  final double feedCost;
  final String feedType;
  final String supplier;
  final String enteredBy;

  const FeedEntry({
    required this.id,
    required this.batchName,
    required this.date,
    required this.feedWeight,
    required this.feedCost,
    this.feedType = '',
    this.supplier = '',
    required this.enteredBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': batchName,
      'date': date.toIso8601String(),
      'feedWeight': feedWeight,
      'feedCost': feedCost,
      'feedType': feedType,
      'supplier': supplier,
      'enteredBy': enteredBy,
    };
  }

  factory FeedEntry.fromJson(Map<String, dynamic> json) {
    return FeedEntry(
      id: json['_id'] ?? '',
      batchName: json['name'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      feedWeight: (json['feedWeight'] ?? 0).toDouble(),
      feedCost: (json['feedCost'] ?? 0).toDouble(),
      feedType: json['feedType'] ?? '',
      supplier: json['supplier'] ?? '',
      enteredBy: json['enteredBy'] ?? '',
    );
  }
}
