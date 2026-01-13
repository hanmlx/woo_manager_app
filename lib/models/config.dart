import 'package:hive/hive.dart';

part 'config.g.dart';

@HiveType(typeId: 3)
class Config extends HiveObject {
  @HiveField(0)
  final String url;

  @HiveField(1)
  final String consumerKey;

  @HiveField(2)
  final String consumerSecret;

  @HiveField(3)
  final DateTime lastUpdated;

  Config({
    required this.url,
    required this.consumerKey,
    required this.consumerSecret,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  factory Config.fromJson(Map<String, dynamic> json) {
    return Config(
      url: json['url'] ?? '',
      consumerKey: json['key'] ?? '',
      consumerSecret: json['secret'] ?? '',
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'key': consumerKey,
      'secret': consumerSecret,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  bool get isValid => url.isNotEmpty && consumerKey.isNotEmpty && consumerSecret.isNotEmpty;
}
