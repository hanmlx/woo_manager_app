import 'package:hive/hive.dart';

part 'pos_order.g.dart';

@HiveType(typeId: 6)
class PosOrder extends HiveObject {
  @HiveField(0)
  final String id; // 本地订单ID (UUID)

  @HiveField(1)
  final DateTime createdAt; // 创建时间

  @HiveField(2)
  final String total; // 总金额

  @HiveField(3)
  final String subtotal; // 小计

  @HiveField(4)
  final String tax; // 税费

  @HiveField(5)
  final List<PosOrderItem> items; // 商品列表

  @HiveField(6)
  final String paymentMethod; // 支付方式

  @HiveField(7)
  final bool synced; // 是否已同步到WooCommerce (始终为false)

  @HiveField(8)
  final String storeId; // 商店ID

  PosOrder({
    required this.id,
    required this.createdAt,
    required this.total,
    required this.subtotal,
    required this.tax,
    required this.items,
    required this.paymentMethod,
    this.synced = false,
    required this.storeId,
  });

  double get totalAmount => double.tryParse(total) ?? 0.0;
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
}

@HiveType(typeId: 7)
class PosOrderItem extends HiveObject {
  @HiveField(0)
  final String name; // 商品名称

  @HiveField(1)
  final String sku; // SKU

  @HiveField(2)
  final int quantity; // 数量

  @HiveField(3)
  final String price; // 单价

  @HiveField(4)
  final String total; // 小计 (数量 * 单价)

  PosOrderItem({
    required this.name,
    required this.sku,
    required this.quantity,
    required this.price,
    required this.total,
  });

  double get totalPrice => double.tryParse(total) ?? 0.0;
}
