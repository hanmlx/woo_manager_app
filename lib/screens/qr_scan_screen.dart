import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../utils/app_localizations.dart';

class QRScanScreen extends StatefulWidget {
  const QRScanScreen({super.key});

  @override
  State<QRScanScreen> createState() => _QRScanScreenState();
}

class _QRScanScreenState extends State<QRScanScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isScanning = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleBarcodeCapture(BarcodeCapture capture) {
    if (!_isScanning) return;

    final barcode = capture.barcodes.first;
    final String? code = barcode.rawValue;

    if (code != null && code.isNotEmpty) {
      _isScanning = false;
      _processQRCode(code);
    }
  }

  void _processQRCode(String code) {
    Map<String, String>? parsedData;

    // 尝试解析 JSON 格式
    try {
      if (code.trim().startsWith('{') || code.trim().startsWith('[')) {
        final dynamic json = jsonDecode(code);
        if (json is Map) {
          final url = _getValue(json, ['url', 'site_url', 'siteUrl']);
          final consumerKey = _getValue(json, ['consumer_key', 'consumerKey', 'ck', 'key']);
          final consumerSecret = _getValue(json, ['consumer_secret', 'consumerSecret', 'cs', 'secret']);
          final name = _getValue(json, ['name', 'store_name', 'storeName']);
          
          if (url != null || consumerKey != null || consumerSecret != null) {
            parsedData = {
              if (url != null) 'url': url,
              if (consumerKey != null) 'consumer_key': consumerKey,
              if (consumerSecret != null) 'consumer_secret': consumerSecret,
              if (name != null) 'name': name,
            };
          }
        }
      }
    } catch (e) {
      // 不是 JSON，尝试解析其他格式
    }

    // 如果 JSON 解析失败，尝试解析其他格式
    if (parsedData == null) {
      parsedData = _parseNonJsonFormat(code);
    }

    if (parsedData != null) {
      Navigator.pop(context, parsedData);
    } else {
      setState(() {
        _isScanning = true;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.get('invalidQRCode')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String? _getValue(Map json, List<String> keys) {
    for (String key in keys) {
      if (json.containsKey(key) && json[key] != null && json[key].toString().isNotEmpty) {
        return json[key].toString();
      }
    }
    return null;
  }

  Map<String, String>? _parseNonJsonFormat(String code) {
    final Map<String, String> result = {};
    
    // 尝试解析格式如: url=xxx&key=yyy&secret=zzz
    if (code.contains('=')) {
      final pairs = code.split('&');
      for (var pair in pairs) {
        final parts = pair.split('=');
        if (parts.length == 2) {
          final key = parts[0].toLowerCase().trim();
          final value = parts[1].trim();
          
          if (key.contains('url')) {
            result['url'] = value;
          } else if (key.contains('key') || key.contains('ck')) {
            result['consumer_key'] = value;
          } else if (key.contains('secret') || key.contains('cs')) {
            result['consumer_secret'] = value;
          } else if (key.contains('name')) {
            result['name'] = value;
          }
        }
      }
      
      // 验证至少包含必要的字段
      if (result.isNotEmpty && (result.containsKey('consumer_key') || result.containsKey('consumer_secret'))) {
        return result;
      }
    }
    
    // 尝试解析 WooCommerce 格式: url|ck_xxx|cs_xxx|name
    if (code.contains('|')) {
      final parts = code.split('|');
      if (parts.length >= 3) {
        result['url'] = parts[0].trim();
        result['consumer_key'] = parts[1].trim();
        result['consumer_secret'] = parts[2].trim();
        if (parts.length >= 4) {
          result['name'] = parts[3].trim();
        }
        return result;
      }
    }
    
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.get('scanQRCode')),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_off),
            onPressed: () {
              // Flash control is handled by mobile_scanner automatically
            },
          ),
        ],
      ),
      body: MobileScanner(
        controller: _controller,
        onDetect: _handleBarcodeCapture,
        errorBuilder: (context, error, child) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.get('scanQRCodeHint'),
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Format: JSON or url|key|secret|name',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
