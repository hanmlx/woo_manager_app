class AppConstants {
  // 应用信息
  static const String appName = 'WooCommerce管理器';
  static const String appVersion = '1.0.0';

  // 货币
  static const String currencySymbol = '€';
  static const String currencyCode = 'EUR';

  // 订单状态
  static const List<String> orderStatuses = [
    'any', 'pending', 'processing', 'on-hold', 
    'completed', 'cancelled', 'refunded', 'failed', 'trash'
  ];
  
  static const Map<String, String> orderStatusLabels = {
    'any': '全部',
    'pending': '待付款',
    'processing': '处理中',
    'on-hold': '暂停',
    'completed': '已完成',
    'cancelled': '已取消',
    'refunded': '已退款',
    'failed': '失败',
    'trash': '回收站',
  };
  
  // 网络配置
  static const int connectTimeout = 30;
  static const int receiveTimeout = 30;
  static const int productsPerPage = 100;
  
  // UI配置
  static const double defaultPadding = 16.0;
  static const double cardRadius = 12.0;
  static const double inputRadius = 8.0;
  
  // 颜色
  static const int primaryColor = 0xFF0073AA;
  static const int successColor = 0xFF4CAF50;
  static const int warningColor = 0xFFFF9800;
  static const int errorColor = 0xFFF44336;
  static const int infoColor = 0xFF2196F3;
}
