import 'package:hive/hive.dart';

part 'customer.g.dart';

@HiveType(typeId: 6)
class Customer extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String firstName;

  @HiveField(3)
  final String lastName;

  @HiveField(4)
  final String? phone;

  @HiveField(5)
  final DateTime dateCreated;

  @HiveField(6)
  final DateTime dateModified;

  @HiveField(7)
  final String role;

  @HiveField(8)
  final int totalOrders;

  @HiveField(9)
  final String totalSpent;

  @HiveField(10)
  final CustomerAddress billing;

  @HiveField(11)
  final CustomerAddress shipping;

  Customer({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    required this.dateCreated,
    required this.dateModified,
    required this.role,
    required this.totalOrders,
    required this.totalSpent,
    required this.billing,
    required this.shipping,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      phone: json['billing']?['phone'],
      dateCreated: json['date_created'] != null
          ? DateTime.parse(json['date_created'])
          : DateTime.now(),
      dateModified: json['date_modified'] != null
          ? DateTime.parse(json['date_modified'])
          : DateTime.now(),
      role: json['role'] ?? 'customer',
      totalOrders: json['orders_count'] ?? 0,
      totalSpent: json['total_spent'] ?? '0',
      billing: CustomerAddress.fromJson(json['billing'] ?? {}),
      shipping: CustomerAddress.fromJson(json['shipping'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'date_created': dateCreated.toIso8601String(),
      'date_modified': dateModified.toIso8601String(),
      'role': role,
      'orders_count': totalOrders,
      'total_spent': totalSpent,
      'billing': billing.toJson(),
      'shipping': shipping.toJson(),
    };
  }

  String get fullName => '$firstName $lastName'.trim();
}

@HiveType(typeId: 9)
class CustomerAddress extends HiveObject {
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

  CustomerAddress({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.address1,
    required this.city,
    required this.postcode,
    required this.country,
  });

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    return CustomerAddress(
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
