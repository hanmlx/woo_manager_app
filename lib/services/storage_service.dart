import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/product.dart';
import '../models/config.dart';
import '../models/scan_record.dart';

class StorageService {
  static const String _configBox = 'config';
  static const String _productsBox = 'products';
  static const String _scanRecordsBox = 'scan_records';

  late Box<Config> _configBoxInstance;
  late Box<Product> _productsBoxInstance;
  late Box<ScanRecord> _scanRecordsBoxInstance;

  /// 初始化Hive
  Future<void> init() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    Hive.init(appDocDir.path);

    // 注册适配器（只注册一次）
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ConfigAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ProductAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ProductImageAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(ScanRecordAdapter());
    }

    // 打开Box
    _configBoxInstance = await Hive.openBox<Config>(_configBox);
    _productsBoxInstance = await Hive.openBox<Product>(_productsBox);
    _scanRecordsBoxInstance = await Hive.openBox<ScanRecord>(_scanRecordsBox);
  }

  // ========== 配置管理 ==========
  
  /// 保存配置
  Future<void> saveConfig(Config config) async {
    await _configBoxInstance.put('current', config);
  }

  /// 获取配置
  Config? getConfig() {
    return _configBoxInstance.get('current');
  }

  /// 删除配置
  Future<void> deleteConfig() async {
    await _configBoxInstance.delete('current');
  }

  // ========== 商品缓存管理 ==========

  /// 保存商品列表
  Future<void> saveProducts(List<Product> products) async {
    await _productsBoxInstance.clear();
    for (var product in products) {
      await _productsBoxInstance.put(product.id, product);
    }
  }

  /// 获取所有商品
  List<Product> getAllProducts() {
    return _productsBoxInstance.values.toList();
  }

  /// 根据ID获取商品
  Product? getProductById(int id) {
    return _productsBoxInstance.get(id);
  }

  /// 清空商品缓存
  Future<void> clearProducts() async {
    await _productsBoxInstance.clear();
  }

  /// 获取商品数量
  int getProductsCount() {
    return _productsBoxInstance.length;
  }

  // ========== 扫描记录管理 ==========

  /// 添加扫描记录
  Future<void> addScanRecord(ScanRecord record) async {
    await _scanRecordsBoxInstance.add(record);
  }

  /// 获取所有扫描记录
  List<ScanRecord> getAllScanRecords() {
    return _scanRecordsBoxInstance.values.toList()
      ..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
  }

  /// 清空扫描记录
  Future<void> clearScanRecords() async {
    await _scanRecordsBoxInstance.clear();
  }

  /// 删除指定扫描记录
  Future<void> deleteScanRecord(int key) async {
    await _scanRecordsBoxInstance.delete(key);
  }

  /// 获取扫描记录数量
  int getScanRecordsCount() {
    return _scanRecordsBoxInstance.length;
  }

  // ========== SharedPreferences 辅助方法 ==========

  /// 保存布尔值
  Future<void> setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  /// 获取布尔值
  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? defaultValue;
  }

  /// 保存字符串
  Future<void> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  /// 获取字符串
  Future<String> getString(String key, {String defaultValue = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key) ?? defaultValue;
  }

  /// 清除所有SharedPreferences
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ========== 语言设置 ==========

  /// 保存语言设置
  Future<void> saveLanguage(String languageCode) async {
    await setString('language', languageCode);
  }

  /// 获取语言设置
  Future<String?> getLanguage() async {
    return await getString('language');
  }
}
