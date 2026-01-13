import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/customer.dart';
import '../models/config.dart';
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

  // 配置
  Config? _config;
  Config? get config => _config;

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
    await _loadConfig();
    await _loadCachedProducts();
    if (_config?.isValid ?? false) {
      _setupAPI();
      await checkConnection();
    }
  }

  /// 加载配置
  Future<void> _loadConfig() async {
    _config = _storageService.getConfig();
    notifyListeners();
  }

  /// 设置API
  void _setupAPI() {
    if (_config == null || !_config!.isValid) return;
    
    _api = WooCommerceAPI(
      baseUrl: _config!.url,
      consumerKey: _config!.consumerKey,
      consumerSecret: _config!.consumerSecret,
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

  /// 保存配置
  Future<bool> saveConfig(Config config) async {
    _setLoading(true);
    _clearError();

    try {
      await _storageService.saveConfig(config);
      _config = config;
      _setupAPI();
      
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
