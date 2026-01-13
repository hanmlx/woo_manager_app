import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 0)
class Product extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String sku;

  @HiveField(3)
  final String globalUniqueId;

  @HiveField(4)
  final String price;

  @HiveField(5)
  final String regularPrice;

  @HiveField(6)
  final String salePrice;

  @HiveField(7)
  final int? stockQuantity;

  @HiveField(8)
  final String stockStatus;

  @HiveField(9)
  final String type;

  @HiveField(10)
  final String status;

  @HiveField(11)
  final String shortDescription;

  @HiveField(12)
  final String description;

  @HiveField(13)
  final List<ProductImage> images;

  @HiveField(14)
  final String? currency;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.globalUniqueId,
    required this.price,
    required this.regularPrice,
    required this.salePrice,
    this.stockQuantity,
    required this.stockStatus,
    required this.type,
    required this.status,
    required this.shortDescription,
    required this.description,
    required this.images,
    this.currency,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      globalUniqueId: json['global_unique_id'] ?? '',
      price: json['price'] ?? '0',
      regularPrice: json['regular_price'] ?? '0',
      salePrice: json['sale_price'] ?? '',
      stockQuantity: json['stock_quantity'],
      stockStatus: json['stock_status'] ?? 'instock',
      type: json['type'] ?? 'simple',
      status: json['status'] ?? 'publish',
      shortDescription: json['short_description']?.replaceAll(RegExp(r'<[^>]*>'), '') ?? '',
      description: json['description']?.replaceAll(RegExp(r'<[^>]*>'), '') ?? '',
      images: (json['images'] as List<dynamic>?)
          ?.map((img) => ProductImage.fromJson(img as Map<String, dynamic>))
          .toList() ?? [],
      currency: json['currency'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'global_unique_id': globalUniqueId,
      'price': price,
      'regular_price': regularPrice,
      'sale_price': salePrice,
      'stock_quantity': stockQuantity,
      'stock_status': stockStatus,
      'type': type,
      'status': status,
      'short_description': shortDescription,
      'description': description,
      'images': images.map((img) => img.toJson()).toList(),
      'currency': currency,
    };
  }
}

@HiveType(typeId: 1)
class ProductImage extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String src;

  @HiveField(2)
  final String? alt;

  ProductImage({
    required this.id,
    required this.src,
    this.alt,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: json['id'] ?? 0,
      src: json['src'] ?? '',
      alt: json['alt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'src': src,
      'alt': alt,
    };
  }
}
