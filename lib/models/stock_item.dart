class StockItem {
  StockItem({
    required this.id,
    required this.brand,
    required this.deviceModel,
    required this.partType,
    required this.name,
    required this.sku,
    required this.quantity,
    required this.minimum,
    required this.unitPrice,
  });

  final String id;
  final String brand;
  final String deviceModel;
  final String partType;
  final String name;
  final String sku;
  int quantity;
  final int minimum;
  final double unitPrice;

  bool get isLow => quantity <= minimum;
  double get value => quantity * unitPrice;

  Map<String, dynamic> toJson() => {
    'id': id,
    'brand': brand,
    'deviceModel': deviceModel,
    'partType': partType,
    'name': name,
    'sku': sku,
    'quantity': quantity,
    'minimum': minimum,
    'unitPrice': unitPrice,
  };

  factory StockItem.fromJson(Map<String, dynamic> json) => StockItem(
    id: json['id'] as String,
    brand: json['brand'] as String? ?? 'Autre',
    deviceModel: json['deviceModel'] as String? ?? 'Non classé',
    partType: json['partType'] as String? ?? 'Autre pièce',
    name: json['name'] as String,
    sku: json['sku'] as String,
    quantity: json['quantity'] as int,
    minimum: json['minimum'] as int,
    unitPrice: (json['unitPrice'] as num).toDouble(),
  );
}
