import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';
import '../models/config.dart';
import '../models/store_config.dart';
import '../models/scan_record.dart';
import '../models/pos_order.dart';

class StorageService {
  static const String _configBox = 'config';
  static const String _productsBox = 'products';
  static const String _scanRecordsBox = 'scan_records';
  static const String _storesBox = 'stores';
  static const String _posOrdersBox = 'pos_orders';

  late Box<Config> _configBoxInstance;
  late Box<Product> _productsBoxInstance;
  late Box<ScanRecord> _scanRecordsBoxInstance;
  late Box<StoreConfig> _storesBoxInstance;
  late Box<Product> _storeProductsBoxInstance;
  late Box<PosOrder> _posOrdersBoxInstance;

  /// 初始化Hive
  Future<void> init() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    Hive.init(appDocDir.path);

    // 关闭所有已打开的 Box（防止文件占用）
    try {
      await Hive.close();
    } catch (e) {
      // 忽略关闭错误
    }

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
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(StoreConfigAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(PosOrderAdapter());
    }
    if (!Hive.isAdapterRegistered(7)) {
      Hive.registerAdapter(PosOrderItemAdapter());
    }

    // 打开Box（添加异常处理）
    try {
      _configBoxInstance = await Hive.openBox<Config>(_configBox);
    } catch (e) {
      // 如果打开失败，删除并重建
      try {
        await Hive.deleteBoxFromDisk(_configBox);
      } catch (deleteError) {
        // 删除失败可能因为文件被占用，忽略
      }
      _configBoxInstance = await Hive.openBox<Config>(_configBox);
    }

    try {
      _productsBoxInstance = await Hive.openBox<Product>(_productsBox);
    } catch (e) {
      try {
        await Hive.deleteBoxFromDisk(_productsBox);
      } catch (deleteError) {
        // 删除失败可能因为文件被占用，忽略
      }
      _productsBoxInstance = await Hive.openBox<Product>(_productsBox);
    }

    try {
      _scanRecordsBoxInstance = await Hive.openBox<ScanRecord>(_scanRecordsBox);
    } catch (e) {
      try {
        await Hive.deleteBoxFromDisk(_scanRecordsBox);
      } catch (deleteError) {
        // 删除失败可能因为文件被占用，忽略
      }
      _scanRecordsBoxInstance = await Hive.openBox<ScanRecord>(_scanRecordsBox);
    }

    try {
      _storesBoxInstance = await Hive.openBox<StoreConfig>(_storesBox);
    } catch (e) {
      try {
        await Hive.deleteBoxFromDisk(_storesBox);
      } catch (deleteError) {
        // 删除失败可能因为文件被占用，忽略
      }
      _storesBoxInstance = await Hive.openBox<StoreConfig>(_storesBox);
    }

    try {
      _posOrdersBoxInstance = await Hive.openBox<PosOrder>(_posOrdersBox);
    } catch (e) {
      try {
        await Hive.deleteBoxFromDisk(_posOrdersBox);
      } catch (deleteError) {
        // 删除失败可能因为文件被占用，忽略
      }
      _posOrdersBoxInstance = await Hive.openBox<PosOrder>(_posOrdersBox);
    }

    // 获取或创建当前商店的产品Box
    await _initCurrentStoreProductsBox();
  }

  /// 初始化当前商店的产品Box
  Future<void> _initCurrentStoreProductsBox() async {
    final currentStoreId = await getCurrentStoreId();
    if (currentStoreId != null) {
      try {
        _storeProductsBoxInstance = await Hive.openBox<Product>('products_$currentStoreId');
      } catch (e) {
        // 如果打开失败，删除并重建
        await Hive.deleteBoxFromDisk('products_$currentStoreId');
        _storeProductsBoxInstance = await Hive.openBox<Product>('products_$currentStoreId');
      }
    } else {
      _storeProductsBoxInstance = _productsBoxInstance;
    }
  }

  // ========== 商店管理 ==========

  /// 添加商店配置
  Future<void> addStore(StoreConfig store) async {
    await _storesBoxInstance.put(store.id, store);
  }

  /// 获取所有商店
  List<StoreConfig> getAllStores() {
    final stores = _storesBoxInstance.values.toList();
    stores.sort((a, b) {
      if (a.lastUsed == null && b.lastUsed == null) {
        return b.createdAt.compareTo(a.createdAt);
      }
      if (a.lastUsed == null) return 1;
      if (b.lastUsed == null) return -1;
      return b.lastUsed!.compareTo(a.lastUsed!);
    });
    return stores;
  }

  /// 获取指定商店
  StoreConfig? getStore(String storeId) {
    return _storesBoxInstance.get(storeId);
  }

  /// 更新商店
  Future<void> updateStore(StoreConfig store) async {
    await _storesBoxInstance.put(store.id, store);
  }

  /// 删除商店
  Future<void> deleteStore(String storeId) async {
    // 删除商店配置
    await _storesBoxInstance.delete(storeId);

    // 删除该商店的产品缓存
    try {
      final productsBox = await Hive.openBox<Product>('products_$storeId');
      await productsBox.clear();
      await productsBox.close();
    } catch (e) {
      // Box可能不存在，忽略错误
    }
  }

  /// 获取当前商店ID
  Future<String?> getCurrentStoreId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('current_store_id');
  }

  /// 设置当前商店
  Future<void> setCurrentStoreId(String storeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_store_id', storeId);

    // 更新最后使用时间
    final store = getStore(storeId);
    if (store != null) {
      final updatedStore = store.copyWith(lastUsed: DateTime.now());
      await updateStore(updatedStore);
    }

    // 重新初始化产品Box
    await _initCurrentStoreProductsBox();
  }

  /// 自动迁移旧的Config到StoreConfig
  Future<bool> migrateConfigToStore() async {
    try {
      final oldConfig = _configBoxInstance.get('current');
      if (oldConfig == null) return false;

      // 检查是否已经迁移过
      final existingStores = getAllStores();
      if (existingStores.isEmpty) {
        // 创建新的商店配置
        final newStore = StoreConfig.fromConfig(oldConfig, null);
        await addStore(newStore);
        await setCurrentStoreId(newStore.id);

        // 删除旧配置
        await _configBoxInstance.delete('current');
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // ========== 兼容旧的Config接口 ==========

  /// 保存配置（已弃用，建议使用addStore）
  @Deprecated('Use addStore instead')
  Future<void> saveConfig(Config config) async {
    await _configBoxInstance.put('current', config);
  }

  /// 获取配置（已弃用，建议使用getStore）
  @Deprecated('Use getStore instead')
  Config? getConfig() {
    return _configBoxInstance.get('current');
  }

  /// 删除配置（已弃用，建议使用deleteStore）
  @Deprecated('Use deleteStore instead')
  Future<void> deleteConfig() async {
    await _configBoxInstance.delete('current');
  }

  // ========== 商品缓存管理 ==========

  /// 保存商品列表（保存到当前商店）
  Future<void> saveProducts(List<Product> products) async {
    await _storeProductsBoxInstance.clear();
    for (var product in products) {
      await _storeProductsBoxInstance.put(product.id, product);
    }
  }

  /// 保存商品列表到指定商店
  Future<void> saveProductsForStore(String storeId, List<Product> products) async {
    final productsBox = await Hive.openBox<Product>('products_$storeId');
    await productsBox.clear();
    for (var product in products) {
      await productsBox.put(product.id, product);
    }
  }

  /// 获取所有商品（当前商店）
  List<Product> getAllProducts() {
    return _storeProductsBoxInstance.values.toList();
  }

  /// 获取指定商店的商品
  List<Product> getProductsForStore(String storeId) {
    try {
      final productsBox = Hive.box<Product>('products_$storeId');
      return productsBox.values.toList();
    } catch (e) {
      return [];
    }
  }

  /// 根据ID获取商品
  Product? getProductById(int id) {
    return _storeProductsBoxInstance.get(id);
  }

  /// 清空商品缓存（当前商店）
  Future<void> clearProducts() async {
    await _storeProductsBoxInstance.clear();
  }

  /// 清空指定商店的商品缓存
  Future<void> clearProductsForStore(String storeId) async {
    try {
      final productsBox = await Hive.openBox<Product>('products_$storeId');
      await productsBox.clear();
    } catch (e) {
      // Box可能不存在，忽略错误
    }
  }

  /// 获取商品数量（当前商店）
  int getProductsCount() {
    return _storeProductsBoxInstance.length;
  }

  /// 获取指定商店的商品数量
  int getProductsCountForStore(String storeId) {
    try {
      final productsBox = Hive.box<Product>('products_$storeId');
      return productsBox.length;
    } catch (e) {
      return 0;
    }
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

  // ========== POS订单管理 ==========

  /// 保存POS订单
  Future<void> savePosOrder(PosOrder order) async {
    await _posOrdersBoxInstance.put(order.id, order);
  }

  /// 获取所有POS订单
  List<PosOrder> getAllPosOrders() {
    return _posOrdersBoxInstance.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// 获取指定商店的POS订单
  List<PosOrder> getPosOrdersForStore(String storeId) {
    return _posOrdersBoxInstance.values
        .where((order) => order.storeId == storeId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// 获取指定日期范围的POS订单
  List<PosOrder> getPosOrdersByDateRange(DateTime start, DateTime end, {String? storeId}) {
    var orders = _posOrdersBoxInstance.values.where((order) {
      final inRange = order.createdAt.isAfter(start) && order.createdAt.isBefore(end);
      final matchesStore = storeId == null || order.storeId == storeId;
      return inRange && matchesStore;
    }).toList();
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  /// 根据ID获取POS订单
  PosOrder? getPosOrderById(String id) {
    return _posOrdersBoxInstance.get(id);
  }

  /// 删除POS订单
  Future<void> deletePosOrder(String id) async {
    await _posOrdersBoxInstance.delete(id);
  }

  /// 清空所有POS订单
  Future<void> clearPosOrders() async {
    await _posOrdersBoxInstance.clear();
  }

  /// 获取POS订单数量
  int getPosOrdersCount() {
    return _posOrdersBoxInstance.length;
  }

  /// 获取指定商店的POS订单数量
  int getPosOrdersCountForStore(String storeId) {
    return _posOrdersBoxInstance.values
        .where((order) => order.storeId == storeId)
        .length;
  }

  // ========== POS购物车缓存 ==========

  /// 保存购物车状态（防止闪退丢失）
  Future<void> saveCartState(String storeId, Map<String, dynamic> cartData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart_$storeId', cartData.toString());
  }

  /// 恢复购物车状态
  Future<String?> getCartState(String storeId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('cart_$storeId');
  }

  /// 清空购物车缓存
  Future<void> clearCartState(String storeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('cart_$storeId');
  }
}

