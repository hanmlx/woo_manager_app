import 'package:flutter/services.dart';

/// 扫码枪服务 - 全局监听扫码枪输入
/// 使用单例模式，确保全局只有一个监听器
class ScanGunService {
  ScanGunService._privateConstructor();

  static final ScanGunService _instance = ScanGunService._privateConstructor();
  static ScanGunService get instance => _instance;

  // 扫码枪相关变量
  String _barcodeBuffer = '';
  DateTime? _lastKeyPressTime;
  static const Duration _scanGunTimeout = Duration(milliseconds: 100);

  // 监听器状态
  bool _isEnabled = false;

  // 扫码完成回调
  Function(String barcode)? _onScanComplete;

  // 当前缓冲区内容回调（用于显示实时扫描状态）
  Function(String buffer)? _onBufferChanged;

  /// 启用扫码枪监听
  void enable({
    Function(String barcode)? onScanComplete,
    Function(String buffer)? onBufferChanged,
  }) {
    if (_isEnabled) return;

    _onScanComplete = onScanComplete;
    _onBufferChanged = onBufferChanged;

    RawKeyboard.instance.addListener(_handleRawKeyEvent);
    _isEnabled = true;
  }

  /// 禁用扫码枪监听
  void disable() {
    if (!_isEnabled) return;

    RawKeyboard.instance.removeListener(_handleRawKeyEvent);
    _isEnabled = false;
    _barcodeBuffer = '';
    _lastKeyPressTime = null;
    _onScanComplete = null;
    _onBufferChanged = null;
  }

  /// 检查是否已启用
  bool get isEnabled => _isEnabled;

  /// 获取当前缓冲区内容
  String get currentBuffer => _barcodeBuffer;

  /// 处理原始键盘事件（扫码枪监听）
  void _handleRawKeyEvent(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      final now = DateTime.now();
      final key = event.logicalKey;

      // 如果是回车键，处理扫描结果
      if (key == LogicalKeyboardKey.enter) {
        if (_barcodeBuffer.isNotEmpty) {
          // 判断是扫码枪还是手动输入
          final isScanGun = _lastKeyPressTime != null &&
              now.difference(_lastKeyPressTime!) < _scanGunTimeout;

          if (isScanGun) {
            // 扫码枪输入，调用回调
            final barcode = _barcodeBuffer;
            Future.delayed(const Duration(milliseconds: 10), () {
              _onScanComplete?.call(barcode);
            });
          }
        }

        // 清空缓冲区
        _barcodeBuffer = '';
        _lastKeyPressTime = null;
        _onBufferChanged?.call('');
        return;
      }

      // 如果是字符键，添加到缓冲区
      if (event.character != null && event.character!.isNotEmpty) {
        final character = event.character!;
        // 只接受可打印字符
        if (character.codeUnitAt(0) >= 32 && character.codeUnitAt(0) <= 126) {
          _barcodeBuffer += character;
          _lastKeyPressTime = now;

          // 通知缓冲区变化
          _onBufferChanged?.call(_barcodeBuffer);

          // 如果缓冲区超过一定长度，重置
          if (_barcodeBuffer.length > 50) {
            _barcodeBuffer = '';
            _lastKeyPressTime = null;
            _onBufferChanged?.call('');
          }
        }
      }
    }
  }

  /// 手动清空缓冲区
  void clearBuffer() {
    _barcodeBuffer = '';
    _lastKeyPressTime = null;
    _onBufferChanged?.call('');
  }
}
