import 'package:dio/dio.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/customer.dart';

class WooCommerceAPI {
  final Dio _dio;
  final String baseUrl;
  final String consumerKey;
  final String consumerSecret;

  WooCommerceAPI({
    required this.baseUrl,
    required this.consumerKey,
    required this.consumerSecret,
    Dio? dio,
  }) : _dio = dio ?? Dio() {
    _dio.options.baseUrl = '$baseUrl/wp-json/wc/v3';
    _dio.options.queryParameters = {
      'consumer_key': consumerKey,
      'consumer_secret': consumerSecret,
    };
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
  }

  /// 测试连接
  Future<Map<String, dynamic>> testConnection() async {
    try {
      final response = await _dio.get('/products', queryParameters: {'per_page': 1});
      return {'success': true, 'message': '连接成功'};
    } on DioException catch (e) {
      String errorMsg = '连接失败';
      if (e.response != null) {
        errorMsg = '错误: ${e.response?.statusCode} - ${e.response?.statusMessage}';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMsg = '连接超时';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMsg = '无法连接到服务器';
      }
      return {'error': errorMsg};
    } catch (e) {
      return {'error': '连接失败: ${e.toString()}'};
    }
  }

  /// 获取所有商品（分页获取）
  Future<List<Product>> getAllProducts({int perPage = 100}) async {
    try {
      List<Product> allProducts = [];
      int page = 1;
      bool hasMore = true;

      while (hasMore) {
        final response = await _dio.get('/products', queryParameters: {
          'per_page': perPage,
          'page': page,
          'status': 'publish',
        });

        if (response.data is List) {
          final products = (response.data as List)
              .map((json) => Product.fromJson(json))
              .toList();
          
          if (products.isEmpty) {
            hasMore = false;
          } else {
            allProducts.addAll(products);
            page++;
          }
        } else {
          hasMore = false;
        }
      }

      return allProducts;
    } catch (e) {
      throw Exception('获取商品失败: ${e.toString()}');
    }
  }

  /// 搜索商品
  Future<List<Product>> searchProducts(String searchTerm) async {
    try {
      final response = await _dio.get('/products', queryParameters: {
        'search': searchTerm,
        'per_page': 100,
      });

      if (response.data is List) {
        return (response.data as List)
            .map((json) => Product.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('搜索商品失败: ${e.toString()}');
    }
  }

  /// 根据SKU获取商品
  Future<Product?> getProductBySKU(String sku) async {
    try {
      final response = await _dio.get('/products', queryParameters: {
        'sku': sku,
      });

      if (response.data is List && (response.data as List).isNotEmpty) {
        return Product.fromJson(response.data[0]);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 根据条码/EAN获取商品
  Future<Product?> getProductByBarcode(String barcode) async {
    try {
      final response = await _dio.get('/products', queryParameters: {
        'global_unique_id': barcode,
      });

      if (response.data is List && (response.data as List).isNotEmpty) {
        return Product.fromJson(response.data[0]);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 获取订单
  Future<List<Order>> getOrders({String status = 'any', int perPage = 50}) async {
    try {
      final response = await _dio.get('/orders', queryParameters: {
        'status': status == 'any' ? 'any' : status,
        'per_page': perPage,
        'orderby': 'date',
        'order': 'desc',
      });

      if (response.data is List) {
        return (response.data as List)
            .map((json) => Order.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('获取订单失败: ${e.toString()}');
    }
  }

  /// 获取客户
  Future<List<Customer>> getCustomers({String search = '', int perPage = 50}) async {
    try {
      Map<String, dynamic> queryParams = {'per_page': perPage};
      if (search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _dio.get('/customers', queryParameters: queryParams);

      if (response.data is List) {
        return (response.data as List)
            .map((json) => Customer.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('获取客户失败: ${e.toString()}');
    }
  }

  /// 本地搜索（用于离线模式）
  List<Product> searchProductsLocal(List<Product> products, String searchTerm) {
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
}
