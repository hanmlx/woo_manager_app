import 'package:hive/hive.dart';

part 'order.g.dart';

@HiveType(typeId: 2)
class Order extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String status;

  @HiveField(2)
  final String currency;

  @HiveField(3)
  final String total;

  @HiveField(4)
  final DateTime dateCreated;

  @HiveField(5)
  final String paymentMethod;

  @HiveField(6)
  final String paymentMethodTitle;

  @HiveField(7)
  final Billing billing;

  @HiveField(8)
  final Shipping shipping;

  @HiveField(9)
  final List<OrderItem> lineItems;

  Order({
    required this.id,
    required this.status,
    required this.currency,
    required this.total,
    required this.dateCreated,
    required this.paymentMethod,
    required this.paymentMethodTitle,
    required this.billing,
    required this.shipping,
    required this.lineItems,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? 0,
      status: json['status'] ?? '',
      currency: json['currency'] ?? '',
      total: json['total'] ?? '0',
      dateCreated: json['date_created'] != null
          ? DateTime.parse(json['date_created'])
          : DateTime.now(),
      paymentMethod: json['payment_method'] ?? '',
      paymentMethodTitle: json['payment_method_title'] ?? '',
      billing: Billing.fromJson(json['billing'] ?? {}),
      shipping: Shipping.fromJson(json['shipping'] ?? {}),
      lineItems: (json['line_items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'currency': currency,
      'total': total,
      'date_created': dateCreated.toIso8601String(),
      'payment_method': paymentMethod,
      'payment_method_title': paymentMethodTitle,
      'billing': billing.toJson(),
      'shipping': shipping.toJson(),
      'line_items': lineItems.map((item) => item.toJson()).toList(),
    };
  }

  String get customerName => '${billing.firstName} ${billing.lastName}'.trim();
}

@HiveType(typeId: 3)
class Billing extends HiveObject {
  @HiveField(0)
  final String firstName;

  @HiveField(1)
  final String lastName;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String phone;

  @HiveField(4)
  final String address1;

  @HiveField(5)
  final String city;

  @HiveField(6)
  final String postcode;

  @HiveField(7)
  final String country;

  Billing({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.address1,
    required this.city,
    required this.postcode,
    required this.country,
  });

  factory Billing.fromJson(Map<String, dynamic> json) {
    return Billing(
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address1: json['address_1'] ?? '',
      city: json['city'] ?? '',
      postcode: json['postcode'] ?? '',
      country: json['country'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'address_1': address1,
      'city': city,
      'postcode': postcode,
      'country': country,
    };
  }
}

@HiveType(typeId: 4)
class Shipping extends HiveObject {
  @HiveField(0)
  final String firstName;

  @HiveField(1)
  final String lastName;

  @HiveField(2)
  final String address1;

  @HiveField(3)
  final String city;

  @HiveField(4)
  final String postcode;

  @HiveField(5)
  final String country;

  Shipping({
    required this.firstName,
    required this.lastName,
    required this.address1,
    required this.city,
    required this.postcode,
    required this.country,
  });

  factory Shipping.fromJson(Map<String, dynamic> json) {
    return Shipping(
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      address1: json['address_1'] ?? '',
      city: json['city'] ?? '',
      postcode: json['postcode'] ?? '',
      country: json['country'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'address_1': address1,
      'city': city,
      'postcode': postcode,
      'country': country,
    };
  }
}

@HiveType(typeId: 5)
class OrderItem extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int productId;

  @HiveField(3)
  final int quantity;

  @HiveField(4)
  final String total;

  OrderItem({
    required this.id,
    required this.name,
    required this.productId,
    required this.quantity,
    required this.total,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      productId: json['product_id'] ?? 0,
      quantity: json['quantity'] ?? 0,
      total: json['total'] ?? '0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'product_id': productId,
      'quantity': quantity,
      'total': total,
    };
  }
}
