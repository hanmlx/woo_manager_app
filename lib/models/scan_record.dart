import 'package:hive/hive.dart';

part 'scan_record.g.dart';

@HiveType(typeId: 2)
class ScanRecord extends HiveObject {
  @HiveField(0)
  final String sku;

  @HiveField(1)
  final String productName;

  @HiveField(2)
  final String price;

  @HiveField(3)
  final int? stock;

  @HiveField(4)
  final DateTime scannedAt;

  ScanRecord({
    required this.sku,
    required this.productName,
    required this.price,
    this.stock,
    DateTime? scannedAt,
  }) : scannedAt = scannedAt ?? DateTime.now();

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    return ScanRecord(
      sku: json['sku'] ?? '',
      productName: json['name'] ?? '',
      price: json['price'] ?? '0',
      stock: json['stock'],
      scannedAt: json['time'] != null
          ? DateTime.parse(json['time'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sku': sku,
      'name': productName,
      'price': price,
      'stock': stock,
      'time': scannedAt.toIso8601String(),
    };
  }
}
