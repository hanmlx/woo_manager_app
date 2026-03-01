import 'dart:async';
import 'dart:io';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pos_order.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb, Uint8List;
import 'package:flutter/services.dart' show rootBundle;

class PrintService {
  static final PrintService _instance = PrintService._internal();
  factory PrintService() => _instance;
  PrintService._internal();

  bool _isConnected = false;
  dynamic _connection;
  final List<dynamic> _printers = [];
  String? _selectedPrinterUrl;

  // PDF 字体（支持法语字符）
  pw.Font? _pdfFont;

  bool get isConnected => _isConnected;
  dynamic get connection => _connection;
  List<dynamic> get printers => _printers;

  // 初始化打印服务
  Future<void> init() async {
    if (Platform.isWindows || Platform.isMacOS || kIsWeb) {
      debugPrint('Initialisation du service d impression (bureau)');
      await _loadSavedPrinter();
      await _loadPDFFont();
    } else {
      debugPrint('Initialisation du service d impression (mobile)');
      // 蓝牙初始化在实际导入的文件中进行
    }
  }

  // 加载 PDF 字体
  Future<void> _loadPDFFont() async {
    try {
      // 加载 Source Code Pro 字体文件（支持欧元符号 € 和法语字符）
      final fontData = await rootBundle.load('assets/fonts/SourceCodePro-Regular.ttf');
      _pdfFont = pw.Font.ttf(fontData);
      debugPrint('Police PDF chargée avec succès');
    } catch (e) {
      debugPrint('Erreur lors du chargement de la police PDF: $e');
      // 如果加载失败，使用默认字体
      _pdfFont = pw.Font.helvetica();
    }
  }

  // 获取可用打印机列表
  Future<List<dynamic>> getPrinters() async {
    if (Platform.isWindows || Platform.isMacOS || kIsWeb) {
      // 桌面平台：返回系统打印机列表
      try {
        final printers = await Printing.listPrinters();
        debugPrint('${printers.length} imprimantes détectées');
        return printers;
      } catch (e) {
        debugPrint('Erreur lors de la récupération des imprimantes: $e');
        return [];
      }
    }

    // 移动平台：返回空列表（需要实际的蓝牙实现）
    debugPrint('La liste des imprimantes Bluetooth doit être implémentée sur Android/iOS');
    return [];
  }

  // 连接打印机
  Future<bool> connect(dynamic device) async {
    if (Platform.isWindows || Platform.isMacOS || kIsWeb) {
      // 桌面平台：保存打印机配置
      if (device != null) {
        _selectedPrinterUrl = device.url;
        _isConnected = true;
        await _savePrinter(device.url);
        debugPrint('Imprimante sélectionnée: ${device.name}');
        return true;
      }
      return false;
    }

    debugPrint('La connexion à l imprimante doit être implémentée sur Android/iOS');
    return false;
  }

  // 断开连接
  Future<void> disconnect() async {
    _connection = null;
    _isConnected = false;
  }

  // 打印80mm小票
  Future<bool> printReceipt(PosOrder order, {String? storeName}) async {
    if (!_isConnected) {
      debugPrint('Imprimante non connectée');
      return false;
    }

    try {
      if (Platform.isWindows || Platform.isMacOS || kIsWeb) {
        // 桌面平台：使用系统打印
        return await _printReceiptDesktop(order, storeName: storeName);
      } else {
        // 移动平台：生成打印数据
        await _generateReceipt(order, storeName: storeName);
        debugPrint('L impression doit être implémentée avec Bluetooth sur Android/iOS');
        return false;
      }
    } catch (e) {
      debugPrint('Erreur d impression: $e');
      return false;
    }
  }

  // 生成80mm小票数据
  Future<List<int>> _generateReceipt(PosOrder order, {String? storeName}) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);
    
    List<int> bytes = [];

    // 店铺名称 (居中，大字体)
    bytes += generator.text(
      storeName ?? 'POS reçu',
      styles: const PosStyles(
        align: PosAlign.center,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
        bold: true,
      ),
    );
    
    bytes += generator.emptyLines(1);

    // 分隔线
    bytes += generator.hr();

    // 表头
    bytes += generator.row([
      PosColumn(
        text: 'SKU',
        width: 14,
        styles: const PosStyles(bold: true),
      ),
      PosColumn(
        text: 'Qté',
        width: 3,
        styles: const PosStyles(bold: true, align: PosAlign.center),
      ),
      PosColumn(
        text: 'Prix',
        width: 5,
        styles: const PosStyles(bold: true, align: PosAlign.right),
      ),
      PosColumn(
        text: 'Total',
        width: 6,
        styles: const PosStyles(bold: true, align: PosAlign.right),
      ),
    ]);

    // 分隔线
    bytes += generator.hr();

    // 商品列表
    for (var item in order.items) {
      bytes += generator.row([
        PosColumn(
          text: item.sku.isNotEmpty ? item.sku : '-',
          width: 14,
          styles: const PosStyles(align: PosAlign.left),
        ),
        PosColumn(
          text: '${item.quantity}',
          width: 3,
          styles: const PosStyles(align: PosAlign.center),
        ),
        PosColumn(
          text: item.price,
          width: 5,
          styles: const PosStyles(align: PosAlign.right),
        ),
        PosColumn(
          text: item.total,
          width: 6,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }

    // 分隔线
    bytes += generator.hr();

    // 合计信息
    bytes += generator.row([
      PosColumn(
        text: 'Nb. articles',
        width: 15,
        styles: const PosStyles(align: PosAlign.left),
      ),
      PosColumn(
        text: '${order.totalItems}',
        width: 13,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    bytes += generator.row([
      PosColumn(
        text: 'Sous-total',
        width: 15,
        styles: const PosStyles(align: PosAlign.left),
      ),
      PosColumn(
        text: order.subtotal,
        width: 13,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    bytes += generator.row([
      PosColumn(
        text: 'TVA',
        width: 15,
        styles: const PosStyles(align: PosAlign.left),
      ),
      PosColumn(
        text: order.tax,
        width: 13,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    // 总计 (加粗、大字体)
    bytes += generator.hr(ch: '=', len: 28);
    bytes += generator.row([
      PosColumn(
        text: 'TOTAL',
        width: 15,
        styles: const PosStyles(
          align: PosAlign.left,
          bold: true,
          height: PosTextSize.size2,
        ),
      ),
      PosColumn(
        text: order.total,
        width: 13,
        styles: const PosStyles(
          align: PosAlign.right,
          bold: true,
          height: PosTextSize.size2,
        ),
      ),
    ]);

    bytes += generator.hr(ch: '=', len: 28);

    bytes += generator.emptyLines(2);

    // 底部提示
    bytes += generator.text(
      'Merci de votre visite !',
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
      ),
    );
    bytes += generator.text(
      'Ticket de caisse - À conserver',
      styles: const PosStyles(
        align: PosAlign.center,
      ),
    );

    bytes += generator.emptyLines(3);

    // 切纸
    bytes += generator.cut();

    return bytes;
  }

  // 测试打印
  Future<bool> testPrint({String? storeName}) async {
    if (Platform.isWindows || Platform.isMacOS || kIsWeb) {
      debugPrint('Test d impression sur bureau');
      final testOrder = PosOrder(
        id: 'TEST-${DateTime.now().millisecondsSinceEpoch}',
        createdAt: DateTime.now(),
        total: '€19.99',
        subtotal: '€18.17',
        tax: '€1.82',
        items: [
          PosOrderItem(
            name: 'Article test',
            sku: 'TEST-001',
            quantity: 1,
            price: '€18.17',
            total: '€18.17',
          ),
        ],
        paymentMethod: 'Espèces',
        synced: false,
        storeId: 'test',
      );
      return await printReceipt(testOrder, storeName: storeName);
    }
    debugPrint('Le test d impression doit être implémenté sur Android/iOS');
    return false;
  }

  // 桌面平台打印（使用系统打印）
  Future<bool> _printReceiptDesktop(PosOrder order, {String? storeName}) async {
    try {
      // 生成 PDF
      final pdfData = await _generatePDF(order, storeName: storeName);

      // 使用系统打印
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfData,
        name: 'Commande_${order.id.substring(0, 8).toUpperCase()}.pdf',
        format: PdfPageFormat.roll80,
      );

      return true;
    } catch (e) {
      debugPrint('Erreur d impression sur bureau: $e');
      return false;
    }
  }

  // 生成 PDF 小票
  Future<Uint8List> _generatePDF(PosOrder order, {String? storeName}) async {
    final pdf = pw.Document();

    // 使用 Helvetica 字体（支持法语字符和欧元符号）
    final font = _pdfFont ?? pw.Font.helvetica();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(8),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // 店铺名称
              pw.Text(
                storeName ?? 'POS reçu',
                style: pw.TextStyle(
                  font: font,
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 8),

              // 分隔线
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 4),

              // 表头
              pw.Row(
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Text(
                      'SKU',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(
                      'Qté',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      'Prix',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      'Total',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 4),
              pw.Divider(thickness: 0.5),
              pw.SizedBox(height: 4),

              // 商品列表
              ...order.items.map((item) {
                return pw.Column(
                  children: [
                    pw.Row(
                      children: [
                        pw.Expanded(
                          flex: 4,
                          child: pw.Text(
                            item.sku.isNotEmpty ? item.sku : '-',
                            style: pw.TextStyle(font: font, fontSize: 9),
                            maxLines: 1,
                          ),
                        ),
                        pw.Expanded(
                          flex: 1,
                          child: pw.Text(
                            '${item.quantity}',
                            style: pw.TextStyle(font: font, fontSize: 9),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Text(
                            item.price,
                            style: pw.TextStyle(font: font, fontSize: 9),
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Text(
                            item.total,
                            style: pw.TextStyle(font: font, fontSize: 9),
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                  ],
                );
              }),

              pw.Divider(thickness: 1),
              pw.SizedBox(height: 4),

              // 合计信息
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Nb. articles', style: pw.TextStyle(font: font, fontSize: 10)),
                  pw.Text('${order.totalItems}', style: pw.TextStyle(font: font, fontSize: 10)),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Sous-total', style: pw.TextStyle(font: font, fontSize: 10)),
                  pw.Text(order.subtotal, style: pw.TextStyle(font: font, fontSize: 10)),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TVA', style: pw.TextStyle(font: font, fontSize: 10)),
                  pw.Text(order.tax, style: pw.TextStyle(font: font, fontSize: 10)),
                ],
              ),

              pw.SizedBox(height: 4),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 4),

              // 总计
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    order.total,
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),

              pw.Divider(thickness: 2),
              pw.SizedBox(height: 16),

              // 底部提示
              pw.Text(
                'Merci de votre visite !',
                style: pw.TextStyle(
                  font: font,
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(
                'Ticket de caisse - À conserver',
                style: pw.TextStyle(font: font, fontSize: 10),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 20),
            ],
          );
        },
      ),
    );

    return await pdf.save();
  }

  // 保存打印机配置
  Future<void> _savePrinter(String printerUrl) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_printer', printerUrl);
  }

  // 加载已保存的打印机
  Future<void> _loadSavedPrinter() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedPrinterUrl = prefs.getString('selected_printer');
    if (_selectedPrinterUrl != null) {
      _isConnected = true;
      debugPrint('Imprimante enregistrée chargée');
    }
  }
}
