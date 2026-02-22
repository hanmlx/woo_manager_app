import 'package:hive/hive.dart';
import 'config.dart';

part 'store_config.g.dart';

@HiveType(typeId: 5)
class StoreConfig extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String url;

  @HiveField(3)
  final String consumerKey;

  @HiveField(4)
  final String consumerSecret;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime? lastUsed;

  StoreConfig({
    required this.id,
    required this.name,
    required this.url,
    required this.consumerKey,
    required this.consumerSecret,
    DateTime? createdAt,
    this.lastUsed,
  })  : createdAt = createdAt ?? DateTime.now();

  factory StoreConfig.fromJson(Map<String, dynamic> json) {
    return StoreConfig(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      url: json['url'] ?? '',
      consumerKey: json['key'] ?? '',
      consumerSecret: json['secret'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      lastUsed: json['last_used'] != null
          ? DateTime.parse(json['last_used'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'url': url,
      'key': consumerKey,
      'secret': consumerSecret,
      'created_at': createdAt.toIso8601String(),
      'last_used': lastUsed?.toIso8601String(),
    };
  }

  /// 从旧的 Config 迁移
  static StoreConfig fromConfig(Config config, String? name) {
    return StoreConfig(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name ?? config.url.replaceAll(RegExp(r'https?://'), '').split('.')[0],
      url: config.url,
      consumerKey: config.consumerKey,
      consumerSecret: config.consumerSecret,
      createdAt: DateTime.now(),
    );
  }

  bool get isValid => url.isNotEmpty && consumerKey.isNotEmpty && consumerSecret.isNotEmpty;

  StoreConfig copyWith({
    String? id,
    String? name,
    String? url,
    String? consumerKey,
    String? consumerSecret,
    DateTime? createdAt,
    DateTime? lastUsed,
  }) {
    return StoreConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      consumerKey: consumerKey ?? this.consumerKey,
      consumerSecret: consumerSecret ?? this.consumerSecret,
      createdAt: createdAt ?? this.createdAt,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }
}
