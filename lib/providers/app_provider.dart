import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/customer.dart';
import '../models/config.dart';
import '../models/store_config.dart';
import '../services/woocommerce_api.dart';
import '../services/storage_service.dart';
import '../utils/connectivity_helper.dart';

enum ConnectionStatus { disconnected, connected, offline }

class AppProvider with ChangeNotifier {
  final StorageService _storageService;
  WooCommerceAPI? _api;

  // StorageService 公开访问
  StorageService get storageService => _storageService;

  // 连接状态
  ConnectionStatus _connectionStatus = ConnectionStatus.disconnected;
  ConnectionStatus get connectionStatus => _connectionStatus;

  bool get isConnected => _connectionStatus == ConnectionStatus.connected;
  bool get isOffline => _connectionStatus == ConnectionStatus.offline;
  String get connectionStatusText {
    switch (_connectionStatus) {
      case ConnectionStatus.connected:
        return '已连接';
      case ConnectionStatus.offline:
        return '离线模式';
      default:
        return '未连接';
    }
  }

  // 商店管理
  List<StoreConfig> _stores = [];
  List<StoreConfig> get stores => _stores;

  StoreConfig? _currentStore;
  StoreConfig? get currentStore => _currentStore;
  String? get currentStoreId => _currentStore?.id;
  String get currentStoreName => _currentStore?.name ?? '';
  bool get hasStores => _stores.isNotEmpty;

  // 兼容旧的Config接口
  Config? _config;
  Config? get config => _currentStore != null
      ? Config(
          url: _currentStore!.url,
          consumerKey: _currentStore!.consumerKey,
          consumerSecret: _currentStore!.consumerSecret,
          lastUpdated: _currentStore!.lastUsed ?? _currentStore!.createdAt,
        )
      : _config;

  // 商品数据
  List<Product> _products = [];
  List<Product> get products => _products;
  List<Product> get filteredProducts => _products;
  bool get hasProducts => _products.isNotEmpty;
  int get productsCount => _products.length;

  // 订单数据
  List<Order> _orders = [];
  List<Order> get orders => _orders;
  bool get hasOrders => _orders.isNotEmpty;

  // 客户数据
  List<Customer> _customers = [];
  List<Customer> get customers => _customers;
  bool get hasCustomers => _customers.isNotEmpty;

  // 加载状态
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // 错误信息
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AppProvider(this._storageService);

  /// 初始化
  Future<void> initialize() async {
    // 自动迁移旧的Config
    await _migrateConfig();

    // 加载商店列表
    await _loadStores();

    // 加载当前商店
    await _loadCurrentStore();

    // 加载缓存商品
    await _loadCachedProducts();

    // 如果有当前商店且有效，设置API并检查连接
    if (_currentStore?.isValid ?? false) {
      _setupAPI();
      await checkConnection();
    }
  }

  /// 迁移旧的Config到新的StoreConfig
  Future<void> _migrateConfig() async {
    final migrated = await _storageService.migrateConfigToStore();
    if (kDebugMode && migrated) {
      print('已迁移旧的Config到新的StoreConfig');
    }
  }

  /// 加载商店列表
  Future<void> _loadStores() async {
    _stores = _storageService.getAllStores();
    notifyListeners();
  }

  /// 加载当前商店
  Future<void> _loadCurrentStore() async {
    final currentStoreId = await _storageService.getCurrentStoreId();
    if (currentStoreId != null) {
      _currentStore = _storageService.getStore(currentStoreId);
      notifyListeners();
    }
  }

  /// 切换商店
  Future<bool> switchStore(String storeId) async {
    final store = _storageService.getStore(storeId);
    if (store == null) {
      _setError('商店不存在');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      // 设置当前商店
      await _storageService.setCurrentStoreId(storeId);
      _currentStore = store;

      // 直接加载缓存数据（零延迟切换）
      await _loadCachedProducts();

      // 设置API
      _setupAPI();

      // 检查连接
      await checkConnection();

      notifyListeners();
      return true;
    } catch (e) {
      _setError('切换商店失败: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 添加商店
  Future<bool> addStore(StoreConfig store) async {
    _setLoading(true);
    _clearError();

    try {
      await _storageService.addStore(store);
      await _loadStores();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('添加商店失败: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 更新商店
  Future<bool> updateStore(StoreConfig store) async {
    _setLoading(true);
    _clearError();

    try {
      await _storageService.updateStore(store);
      await _loadStores();

      // 如果是当前商店，更新缓存
      if (_currentStore?.id == store.id) {
        _currentStore = store;
        _setupAPI();
      }

      notifyListeners();
      return true;
    } catch (e) {
      _setError('更新商店失败: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 删除商店
  Future<bool> deleteStore(String storeId) async {
    _setLoading(true);
    _clearError();

    try {
      // 不能删除当前商店
      if (_currentStore?.id == storeId) {
        _setError('不能删除当前使用的商店');
        return false;
      }

      await _storageService.deleteStore(storeId);
      await _loadStores();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('删除商店失败: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 设置API
  void _setupAPI() {
    if (_currentStore == null || !_currentStore!.isValid) return;

    _api = WooCommerceAPI(
      baseUrl: _currentStore!.url,
      consumerKey: _currentStore!.consumerKey,
      consumerSecret: _currentStore!.consumerSecret,
    );
  }

  /// 检查连接
  Future<void> checkConnection() async {
    _setLoading(true);
    _clearError();

    try {
      final isOnline = await ConnectivityHelper.isConnected();

      if (!isOnline) {
        _connectionStatus = ConnectionStatus.offline;
        notifyListeners();
        return;
      }

      if (_api == null) return;

      final result = await _api!.testConnection();

      if (result.containsKey('error')) {
        _connectionStatus = ConnectionStatus.offline;
      } else {
        _connectionStatus = ConnectionStatus.connected;
      }
    } catch (e) {
      _connectionStatus = ConnectionStatus.offline;
    } finally {
      _setLoading(false);
    }
  }

  /// 保存配置（兼容旧接口）
  Future<bool> saveConfig(Config config) async {
    _setLoading(true);
    _clearError();

    try {
      // 如果没有商店，创建一个新的商店
      if (_stores.isEmpty) {
        final newStore = StoreConfig.fromConfig(config, null);
        await addStore(newStore);
        await switchStore(newStore.id);
      } else {
        // 更新当前商店
        if (_currentStore != null) {
          final updatedStore = _currentStore!.copyWith(
            url: config.url,
            consumerKey: config.consumerKey,
            consumerSecret: config.consumerSecret,
          );
          await updateStore(updatedStore);
        }
      }

      final result = await _api!.testConnection();
      if (result.containsKey('error')) {
        _setError(result['error']);
        return false;
      }

      _connectionStatus = ConnectionStatus.connected;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('保存配置失败: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 加载缓存的商品
  Future<void> _loadCachedProducts() async {
    _products = _storageService.getAllProducts();
    notifyListeners();
  }

  /// 同步所有商品
  Future<bool> syncAllProducts() async {
    if (_api == null) {
      _setError('API未初始化');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      final products = await _api!.getAllProducts();
      _products = products;

      await _storageService.saveProducts(products);

      _connectionStatus = ConnectionStatus.connected;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('同步商品失败: ${e.toString()}');

      // 如果有缓存，切换到离线模式
      if (_products.isNotEmpty) {
        _connectionStatus = ConnectionStatus.offline;
        notifyListeners();
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 本地搜索辅助方法
  List<Product> _searchProductsLocal(List<Product> products, String searchTerm) {
    final lowerSearch = searchTerm.toLowerCase().trim();

    return products.where((product) {
      // 搜索商品名称
      final nameMatch = product.name.toLowerCase().contains(lowerSearch);

      // 搜索SKU（处理空值）
      final skuMatch = product.sku.isNotEmpty && product.sku.toLowerCase().contains(lowerSearch);

      // 搜索EAN码（处理空值）
      final eanMatch = product.globalUniqueId.isNotEmpty && product.globalUniqueId.toLowerCase().contains(lowerSearch);

      return nameMatch || skuMatch || eanMatch;
    }).toList();
  }

  /// 搜索商品（始终使用本地搜索，支持SKU和EAN）
  Future<bool> searchProducts(String searchTerm) async {
    if (searchTerm.isEmpty) {
      _products = _storageService.getAllProducts();
      notifyListeners();
      return true;
    }

    // 始终使用本地搜索，确保支持SKU和EAN搜索
    final allProducts = _storageService.getAllProducts();
    _products = _searchProductsLocal(allProducts, searchTerm);
    notifyListeners();

    return _products.isNotEmpty;
  }

  /// 加载订单
  Future<bool> loadOrders({String status = 'any'}) async {
    if (_api == null) {
      _setError('API未初始化');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      _orders = await _api!.getOrders(status: status);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('加载订单失败: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 加载客户
  Future<bool> loadCustomers({String search = ''}) async {
    if (_api == null) {
      _setError('API未初始化');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      _customers = await _api!.getCustomers(search: search);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('加载客户失败: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 扫码查询商品
  Product? scanProduct(String barcode) {
    // 优先搜索本地缓存
    final cachedProducts = _storageService.getAllProducts();
    final results = _searchProductsLocal(cachedProducts, barcode);

    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  /// 辅助方法
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
  }
}
