import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/pos_order.dart';
import 'package:flutter/foundation.dart' show debugPrint, Uint8List;
import 'package:flutter/services.dart' show rootBundle;

class PrintService {
  static final PrintService _instance = PrintService._internal();
  factory PrintService() => _instance;
  PrintService._internal();

  // PDF 字体（使用 Noto Sans SC 支持中文/法文/拉丁字符）
  pw.Font? _pdfFont;

  // 初始化打印服务
  Future<void> init() async {
    debugPrint('Initialisation du service d impression');
    await _loadPDFFont();
  }

  // 加载 PDF 字体（使用 Noto Sans SC，支持中文字符避免方块）
  Future<void> _loadPDFFont() async {
    try {
      final fontData = await rootBundle.load('assets/fonts/NotoSansSC-Regular.ttf');
      _pdfFont = pw.Font.ttf(fontData);
      debugPrint('Police PDF chargée (Noto Sans SC)');
    } catch (e) {
      debugPrint('Erreur chargement police CJK: $e, fallback Helvetica');
      _pdfFont = pw.Font.helvetica();
    }
  }

  // 打印小票 - 所有平台通用
  Future<bool> printReceipt(PosOrder order, {String? storeName}) async {
    try {
      // 生成 PDF
      final pdfData = await _generatePDF(order, storeName: storeName);
      debugPrint('PDF généré: ${pdfData.length} bytes');

      // 使用系统打印对话框（所有平台通用）
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfData,
        name: 'Reçu',
        format: PdfPageFormat.roll80,
      );

      debugPrint('Impression lancée avec succès');
      return true;
    } catch (e) {
      debugPrint('Erreur d impression: $e');
      return false;
    }
  }

  // 生成 PDF 小票
  Future<Uint8List> _generatePDF(PosOrder order, {String? storeName}) async {
    final pdf = pw.Document();

    // 使用 Noto Sans SC 字体（支持中文、法语字符和欧元符号）
    final font = _pdfFont ?? pw.Font.helvetica();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(8),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // 小票标题
              pw.Text(
                'Reçu',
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

  // 测试打印
  Future<bool> testPrint({String? storeName}) async {
    debugPrint('Test d impression');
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

  // 生成 ESC/POS 指令（用于蓝牙打印机）
  Future<List<int>> generateEscPosBytes(PosOrder order, {String? storeName}) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);

    List<int> bytes = [];

    // 小票标题 (居中，大字体)
    bytes += generator.text(
      'Reçu',
      styles: const PosStyles(
        align: PosAlign.center,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
        bold: true,
      ),
    );

    bytes += generator.emptyLines(1);
    bytes += generator.hr();

    // 表头
    bytes += generator.row([
      PosColumn(text: 'SKU', width: 14, styles: const PosStyles(bold: true)),
      PosColumn(text: 'Qté', width: 3, styles: const PosStyles(bold: true, align: PosAlign.center)),
      PosColumn(text: 'Prix', width: 5, styles: const PosStyles(bold: true, align: PosAlign.right)),
      PosColumn(text: 'Total', width: 6, styles: const PosStyles(bold: true, align: PosAlign.right)),
    ]);

    bytes += generator.hr();

    // 商品列表
    for (var item in order.items) {
      bytes += generator.row([
        PosColumn(text: item.sku.isNotEmpty ? item.sku : '-', width: 14),
        PosColumn(text: '${item.quantity}', width: 3, styles: const PosStyles(align: PosAlign.center)),
        PosColumn(text: item.price, width: 5, styles: const PosStyles(align: PosAlign.right)),
        PosColumn(text: item.total, width: 6, styles: const PosStyles(align: PosAlign.right)),
      ]);
    }

    bytes += generator.hr();
    bytes += generator.row([
      PosColumn(text: 'Nb. articles', width: 15, styles: const PosStyles(align: PosAlign.left)),
      PosColumn(text: '${order.totalItems}', width: 13, styles: const PosStyles(align: PosAlign.right)),
    ]);
    bytes += generator.row([
      PosColumn(text: 'Sous-total', width: 15, styles: const PosStyles(align: PosAlign.left)),
      PosColumn(text: order.subtotal, width: 13, styles: const PosStyles(align: PosAlign.right)),
    ]);
    bytes += generator.row([
      PosColumn(text: 'TVA', width: 15, styles: const PosStyles(align: PosAlign.left)),
      PosColumn(text: order.tax, width: 13, styles: const PosStyles(align: PosAlign.right)),
    ]);

    bytes += generator.hr(ch: '=', len: 28);
    bytes += generator.row([
      PosColumn(
        text: 'TOTAL',
        width: 15,
        styles: const PosStyles(align: PosAlign.left, bold: true, height: PosTextSize.size2),
      ),
      PosColumn(
        text: order.total,
        width: 13,
        styles: const PosStyles(align: PosAlign.right, bold: true, height: PosTextSize.size2),
      ),
    ]);

    bytes += generator.hr(ch: '=', len: 28);
    bytes += generator.emptyLines(2);
    bytes += generator.text('Merci de votre visite !', styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += generator.text('Ticket de caisse - À conserver', styles: const PosStyles(align: PosAlign.center));
    bytes += generator.emptyLines(3);
    bytes += generator.cut();

    return bytes;
  }
}
