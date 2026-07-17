enum RepairStatus {
  received('Reçu'),
  diagnosis('Diagnostic'),
  waitingPart('Attente de pièce'),
  repairing('En réparation'),
  ready('Prêt'),
  delivered('Livré');

  const RepairStatus(this.label);
  final String label;
}

class StatusEvent {
  const StatusEvent({
    required this.status,
    required this.date,
    required this.note,
  });

  final RepairStatus status;
  final DateTime date;
  final String note;

  Map<String, dynamic> toJson() => {
    'status': status.name,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory StatusEvent.fromJson(Map<String, dynamic> json) => StatusEvent(
    status: RepairStatus.values.byName(json['status'] as String),
    date: DateTime.parse(json['date'] as String),
    note: json['note'] as String? ?? '',
  );
}

class Repair {
  Repair({
    required this.id,
    required this.customerId,
    required this.customer,
    required this.phone,
    required this.email,
    required this.deviceType,
    required this.brand,
    required this.model,
    required this.serialNumber,
    required this.issue,
    required this.diagnosis,
    required this.status,
    required this.createdAt,
    required this.dueAt,
    required this.partsCost,
    required this.laborCost,
    required this.history,
    this.vatRate = 0.20,
  });

  final String id;
  final String customerId;
  final String customer;
  final String phone;
  final String email;
  final String deviceType;
  final String brand;
  final String model;
  final String serialNumber;
  final String issue;
  String diagnosis;
  RepairStatus status;
  final DateTime createdAt;
  final DateTime dueAt;
  final double partsCost;
  final double laborCost;
  final double vatRate;
  final List<StatusEvent> history;

  String get device => '$brand $model';
  double get subtotal => partsCost + laborCost;
  double get vatAmount => subtotal * vatRate;
  double get total => subtotal + vatAmount;
  bool get isLate =>
      dueAt.isBefore(DateTime.now()) &&
      status != RepairStatus.delivered &&
      status != RepairStatus.ready;

  Map<String, dynamic> toJson() => {
    'id': id,
    'customerId': customerId,
    'customer': customer,
    'phone': phone,
    'email': email,
    'deviceType': deviceType,
    'brand': brand,
    'model': model,
    'serialNumber': serialNumber,
    'issue': issue,
    'diagnosis': diagnosis,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'dueAt': dueAt.toIso8601String(),
    'partsCost': partsCost,
    'laborCost': laborCost,
    'vatRate': vatRate,
    'history': history.map((event) => event.toJson()).toList(),
  };

  factory Repair.fromJson(Map<String, dynamic> json) => Repair(
    id: json['id'] as String,
    customerId: json['customerId'] as String? ?? '',
    customer: json['customer'] as String,
    phone: json['phone'] as String? ?? '',
    email: json['email'] as String? ?? '',
    deviceType: json['deviceType'] as String? ?? 'Téléphone',
    brand: json['brand'] as String? ?? '',
    model: json['model'] as String? ?? '',
    serialNumber: json['serialNumber'] as String? ?? '',
    issue: json['issue'] as String,
    diagnosis: json['diagnosis'] as String? ?? '',
    status: RepairStatus.values.byName(json['status'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    dueAt: DateTime.parse(json['dueAt'] as String),
    partsCost: (json['partsCost'] as num).toDouble(),
    laborCost: (json['laborCost'] as num).toDouble(),
    vatRate: (json['vatRate'] as num?)?.toDouble() ?? 0.20,
    history: (json['history'] as List<dynamic>? ?? [])
        .map((item) => StatusEvent.fromJson(item as Map<String, dynamic>))
        .toList(),
  );
}
