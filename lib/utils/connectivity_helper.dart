import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityHelper {
  /// 检查是否联网
  static Future<bool> isConnected() async {
    final connectivityResult = await (Connectivity().checkConnectivity());
    
    return connectivityResult != ConnectivityResult.none;
  }

  /// 监听网络状态变化
  static Stream<ConnectivityResult> onConnectivityChanged() {
    return Connectivity().onConnectivityChanged;
  }
}
