import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/scan_record.dart';
import '../services/storage_service.dart';
import '../models/product.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../utils/app_localizations.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final TextEditingController _skuController = TextEditingController();
  final StorageService _storageService = StorageService();

  Product? _scannedProduct;
  bool _isScanning = true;
  List<ScanRecord> _scanHistory = [];

  // 扫码枪相关变量
  String _barcodeBuffer = '';
  DateTime? _lastKeyPressTime;
  static const Duration _scanGunTimeout = Duration(milliseconds: 100);

  @override
  void initState() {
    super.initState();
    _loadScanHistory();
    _enableScanGunListener();
  }

  @override
  void dispose() {
    _skuController.dispose();
    _disableScanGunListener();
    super.dispose();
  }

  /// 启用扫码枪监听
  void _enableScanGunListener() {
    RawKeyboard.instance.addListener(_handleRawKeyEvent);
  }

  /// 禁用扫码枪监听
  void _disableScanGunListener() {
    RawKeyboard.instance.removeListener(_handleRawKeyEvent);
  }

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
            // 延迟一小段时间再处理，避免键盘事件冲突
            Future.delayed(const Duration(milliseconds: 10), () {
              _handleScan(_barcodeBuffer);
            });
          }
        }

        // 清空缓冲区
        _barcodeBuffer = '';
        _lastKeyPressTime = null;
        return;
      }

      // 如果是字符键，添加到缓冲区
      if (event.character != null && event.character!.isNotEmpty) {
        final character = event.character!;
        // 只接受可打印字符
        if (character.codeUnitAt(0) >= 32 && character.codeUnitAt(0) <= 126) {
          _barcodeBuffer += character;
          _lastKeyPressTime = now;

          // 如果缓冲区超过一定长度，重置
          if (_barcodeBuffer.length > 50) {
            _barcodeBuffer = '';
            _lastKeyPressTime = null;
          }
        }
      }
    }
  }

  Future<void> _loadScanHistory() async {
    await _storageService.init();
    setState(() {
      _scanHistory = _storageService.getAllScanRecords();
    });
  }

  void _handleManualInput() {
    final sku = _skuController.text.trim();
    if (sku.isNotEmpty) {
      _handleScan(sku);
    }
  }

  void _handleScan(String barcode) {
    final product = context.read<AppProvider>().scanProduct(barcode);

    if (product != null) {
      // 保存扫描记录
      final record = ScanRecord(
        sku: barcode,
        productName: product.name,
        price: product.price,
        stock: product.stockQuantity,
      );

      _storageService.addScanRecord(record);
      _loadScanHistory();

      setState(() {
        _scannedProduct = product;
        _isScanning = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.get('scanSuccess')}: ${product.name}'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.get('productNotFoundMsg')),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );

      // 产品未找到时，重置为扫描状态
      setState(() {
        _scannedProduct = null;
        _isScanning = true;
      });
    }
  }

  Future<void> _exportScanHistory() async {
    if (_scanHistory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.get('noRecordsToExport'))),
      );
      return;
    }

    // 简单实现：显示JSON
    final data = _scanHistory.map((r) => r.toJson()).toList();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.get('exportSuccess')),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Text(data.toString()),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.get('close')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_isScanning)
          _buildScanner()
        else
          _buildScanResult(),
        Expanded(
          child: _buildScanHistory(),
        ),
      ],
    );
  }

  Widget _buildScanner() {
    // Windows 平台不支持摄像头扫描，只显示提示
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _barcodeBuffer.isNotEmpty ? Colors.blue : Colors.grey[300]!, width: 2),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.qr_code_scanner,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '请使用扫码枪',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '扫描条码后自动查询商品',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[400],
              ),
            ),
            if (_barcodeBuffer.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue),
                ),
                child: Text(
                  '扫描中: $_barcodeBuffer',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScanResult() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _skuController,
                  decoration: const InputDecoration(
                    hintText: '输入SKU或条码',
                    prefixIcon: Icon(Icons.input),
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _handleManualInput(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _handleManualInput,
                icon: const Icon(Icons.search),
              ),
              IconButton.filled(
                onPressed: () {
                  setState(() {
                    _isScanning = true;
                    _scannedProduct = null;
                    _skuController.clear();
                  });
                },
                icon: const Icon(Icons.qr_code_scanner),
              ),
            ],
          ),
          if (_scannedProduct != null) ...[
            const SizedBox(height: 16),
            _buildProductCard(_scannedProduct!),
          ],
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            _buildDetailRow('SKU', product.sku),
            _buildDetailRow('EAN码', product.globalUniqueId),
            _buildDetailRow('价格', '€${product.price}'),
            _buildDetailRow('库存', product.stockQuantity?.toString() ?? 'N/A'),
            _buildDetailRow('状态', product.stockStatus),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildScanHistory() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.get('scanHistory'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_scanHistory.isNotEmpty)
                TextButton.icon(
                  onPressed: _exportScanHistory,
                  icon: const Icon(Icons.download),
                  label: Text(AppLocalizations.get('export')),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _scanHistory.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.get('noScanRecords'),
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _scanHistory.length,
                    itemBuilder: (context, index) {
                      final record = _scanHistory[index];
                      return ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.qr_code_2),
                        ),
                        title: Text(record.productName),
                        subtitle: Text(
                          'SKU: ${record.sku}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '€${record.price}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            Text(
                              DateFormat('MM-dd HH:mm').format(record.scannedAt),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
