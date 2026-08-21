class EggEntry {
  final String id;
  final String batchName;
  final DateTime date;
  final int eggsProduced;
  final int eggsSold;
  final int damagedEggs;
  final double eggPrice;
  final double profitPerEgg;
  final double salesAmount;
  final double profit;
  final String enteredBy;

  const EggEntry({
    required this.id,
    required this.batchName,
    required this.date,
    required this.eggsProduced,
    required this.eggsSold,
    this.damagedEggs = 0,
    required this.eggPrice,
    this.profitPerEgg = 0.0,
    this.salesAmount = 0.0,
    this.profit = 0.0,
    required this.enteredBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': batchName,
      'date': date.toIso8601String(),
      'eggsProduced': eggsProduced,
      'eggsSold': eggsSold,
      'damagedEggs': damagedEggs,
      'eggPrice': eggPrice,
      'profitPerEgg': profitPerEgg,
      'enteredBy': enteredBy,
    };
  }

  factory EggEntry.fromJson(Map<String, dynamic> json) {
    return EggEntry(
      id: json['_id'] ?? '',
      batchName: json['name'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      eggsProduced: json['eggsProduced'] ?? 0,
      eggsSold: json['eggsSold'] ?? 0,
      damagedEggs: json['damagedEggs'] ?? 0,
      eggPrice: (json['eggPrice'] ?? 0).toDouble(),
      profitPerEgg: (json['profitPerEgg'] ?? 0).toDouble(),
      salesAmount: (json['salesAmount'] ?? 0).toDouble(),
      profit: (json['profit'] ?? 0).toDouble(),
      enteredBy: json['enteredBy'] ?? '',
    );
  }
}
