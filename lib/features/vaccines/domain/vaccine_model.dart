class MedicineEntry {
  final String id;
  final String batchId;
  final String batchName;
  final DateTime date;
  final String type;
  final String medicineName;
  final String dosage;
  final int quantity;
  final String unitType;
  final double cost;
  final String notes;
  final String enteredBy;

  const MedicineEntry({
    required this.id,
    required this.batchId,
    required this.batchName,
    required this.date,
    required this.type,
    required this.medicineName,
    required this.dosage,
    required this.quantity,
    this.unitType = 'Packet',
    required this.cost,
    this.notes = '',
    required this.enteredBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'batchId': batchId,
      'name': batchName,
      'date': date.toIso8601String(),
      'type': type,
      'medicineName': medicineName,
      'dosage': dosage,
      'quantity': quantity,
      'unitType': unitType,
      'cost': cost,
      'notes': notes,
      'enteredBy': enteredBy,
    };
  }

  factory MedicineEntry.fromJson(Map<String, dynamic> json) {
    return MedicineEntry(
      id: json['_id'] ?? '',
      batchId: json['batchId'] ?? '',
      batchName: json['name'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      type: json['type'] ?? 'Medicine',
      medicineName: json['medicineName'] ?? '',
      dosage: json['dosage'] ?? '',
      quantity: json['quantity'] ?? 1,
      unitType: json['unitType'] ?? 'Packet',
      cost: (json['cost'] ?? 0).toDouble(),
      notes: json['notes'] ?? '',
      enteredBy: json['enteredBy'] ?? '',
    );
  }
}
