import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/app_provider.dart';
import '../models/product.dart';
import '../utils/app_localizations.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  List<Product> _searchResults = [];
  List<CartItem> _cartItems = [];

  // 扫码枪相关
  String _barcodeBuffer = '';
  DateTime? _lastKeyPressTime;
  static const Duration _scanGunTimeout = Duration(milliseconds: 100);

  // 手机端购物车全屏展开状态
  bool _isCartExpanded = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.requestFocus();
    _enableScanGunListener();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _disableScanGunListener();
    super.dispose();
  }

  void _enableScanGunListener() {
    RawKeyboard.instance.addListener(_handleRawKeyEvent);
  }

  void _disableScanGunListener() {
    RawKeyboard.instance.removeListener(_handleRawKeyEvent);
  }

  void _handleRawKeyEvent(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      final now = DateTime.now();
      final key = event.logicalKey;

      if (key == LogicalKeyboardKey.enter) {
        if (_barcodeBuffer.isNotEmpty) {
          final isScanGun = _lastKeyPressTime != null &&
              now.difference(_lastKeyPressTime!) < _scanGunTimeout;

          if (isScanGun) {
            _handleBarcodeScan(_barcodeBuffer);
          }

          _barcodeBuffer = '';
        }
        _lastKeyPressTime = null;
        return;
      }

      if (event.character != null && event.character!.isNotEmpty) {
        final character = event.character!;
        if (character.codeUnitAt(0) >= 32 && character.codeUnitAt(0) <= 126) {
          _barcodeBuffer += character;
          _lastKeyPressTime = now;

          if (_barcodeBuffer.length > 50) {
            _barcodeBuffer = '';
            _lastKeyPressTime = null;
          }
        }
      }
    }
  }

  Future<void> _handleBarcodeScan(String barcode) async {
    final product = context.read<AppProvider>().scanProduct(barcode);
    if (product != null) {
      _addToCart(product);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.get('productNotFoundMsg')}: $barcode'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(AppLocalizations.get('posCheckout')),
        backgroundColor: Colors.green[600],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cartItems.isEmpty ? null : _clearCart,
            tooltip: AppLocalizations.get('clear'),
          ),
        ],
      ),
      body: isSmallScreen
          ? _buildMobileLayout()
          : _buildDesktopLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        Expanded(
          flex: 6,
          child: _buildProductSection(),
        ),
        Container(
          width: 1,
          color: Colors.grey[300],
        ),
        Expanded(
          flex: 4,
          child: _buildCartSection(),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              flex: 1,
              child: _buildProductSection(),
            ),
            Container(
              height: 1,
              color: Colors.grey[300],
            ),
            Expanded(
              flex: 2,
              child: _buildCartSection(),
            ),
          ],
        ),
        if (_isCartExpanded)
          Positioned.fill(
            child: _buildFullScreenCart(),
          ),
      ],
    );
  }

  Widget _buildProductSection() {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    return Column(
      children: [
        _buildSearchHeader(),
        Expanded(
          child: _searchResults.isEmpty
              ? _buildEmptyState()
              : _buildProductGrid(),
        ),
      ],
    );
  }

  Widget _buildSearchHeader() {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 8 : 16, vertical: isSmallScreen ? 6 : 16),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: AppLocalizations.get('searchProduct'),
                prefixIcon: Icon(Icons.search, size: isSmallScreen ? 18 : 24),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, size: isSmallScreen ? 16 : 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchResults = []);
                        },
                        padding: EdgeInsets.all(isSmallScreen ? 4 : 8),
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 10 : 12,
                  vertical: isSmallScreen ? 6 : 12,
                ),
              ),
              textInputAction: TextInputAction.search,
              style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
              onChanged: (value) {
                if (value.isEmpty) {
                  setState(() => _searchResults = []);
                }
              },
              onSubmitted: (_) => _searchProducts(),
            ),
          ),
          SizedBox(width: isSmallScreen ? 6 : 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 8 : 12, vertical: isSmallScreen ? 4 : 8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(isSmallScreen ? 6 : 8),
            ),
            child: Row(
              children: [
                Icon(Icons.qr_code_scanner, color: Colors.blue[700], size: isSmallScreen ? 16 : 20),
                SizedBox(width: isSmallScreen ? 2 : 4),
                Text(
                  '扫码',
                  style: TextStyle(color: Colors.blue[700], fontSize: isSmallScreen ? 10 : 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 16 : 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.search_outlined,
                  size: isSmallScreen ? 40 : 64,
                  color: Colors.grey[400],
                ),
              ),
              SizedBox(height: isSmallScreen ? 16 : 24),
              Text(
                '搜索商品或扫码',
                style: TextStyle(
                  fontSize: isSmallScreen ? 14 : 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: isSmallScreen ? 4 : 8),
              Text(
                '输入商品名称、SKU 或 EAN 码',
                style: TextStyle(
                  fontSize: isSmallScreen ? 10 : 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final crossAxisCount = isSmallScreen ? 2 : 3;
    
    return GridView.builder(
      padding: EdgeInsets.all(isSmallScreen ? 6 : 12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: isSmallScreen ? 6 : 12,
        mainAxisSpacing: isSmallScreen ? 6 : 12,
        childAspectRatio: isSmallScreen ? 0.7 : 0.75,
      ),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        return _buildProductCard(_searchResults[index]);
      },
    );
  }

  Widget _buildProductCard(Product product) {
    final hasImage = product.images.isNotEmpty;
    final inStock = product.stockQuantity == null || product.stockQuantity! > 0;
    final isDiscounted = product.salePrice.isNotEmpty && 
                         product.salePrice != product.price;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: () => _addToCart(product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: hasImage
                  ? CachedNetworkImage(
                      imageUrl: product.images.first.src,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[200],
                        child: Center(
                          child: SizedBox(
                            width: isSmallScreen ? 20 : 24,
                            height: isSmallScreen ? 20 : 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[200],
                        child: Icon(Icons.image_not_supported, color: Colors.grey[400], size: isSmallScreen ? 32 : 48),
                      ),
                    )
                  : Container(
                      color: Colors.grey[200],
                      child: Icon(Icons.inventory_2, size: isSmallScreen ? 32 : 48, color: Colors.grey[400]),
                    ),
            ),
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 6 : 10),
              color: inStock ? Colors.white : Colors.red[50],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 10 : 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isSmallScreen ? 2 : 4),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 6, vertical: isSmallScreen ? 1 : 3),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(isSmallScreen ? 3 : 4),
                      border: Border.all(color: Colors.blue[200]!, width: 1),
                    ),
                    child: Text(
                      'SKU: ${product.sku}',
                      style: TextStyle(
                        color: Colors.blue[800],
                        fontSize: isSmallScreen ? 8 : 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 3 : 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (!inStock)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 6, vertical: isSmallScreen ? 1 : 2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(isSmallScreen ? 3 : 4),
                          ),
                          child: Text(
                            '缺货',
                            style: TextStyle(color: Colors.white, fontSize: isSmallScreen ? 8 : 10),
                          ),
                        )
                      else if (product.stockQuantity != null && product.stockQuantity! < 5)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 6, vertical: isSmallScreen ? 1 : 2),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(isSmallScreen ? 3 : 4),
                          ),
                          child: Text(
                            '库存: ${product.stockQuantity}',
                            style: TextStyle(color: Colors.white, fontSize: isSmallScreen ? 8 : 10),
                          ),
                        )
                      else
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 6, vertical: isSmallScreen ? 1 : 2),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(isSmallScreen ? 3 : 4),
                            border: Border.all(color: Colors.green[300]!),
                          ),
                          child: Text(
                            '库存充足',
                            style: TextStyle(color: Colors.green[700], fontSize: isSmallScreen ? 8 : 10),
                          ),
                        ),
                      Row(
                        children: [
                          if (isDiscounted) ...[
                            Text(
                              '€${product.regularPrice}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                decoration: TextDecoration.lineThrough,
                                fontSize: isSmallScreen ? 8 : 11,
                              ),
                            ),
                            SizedBox(width: isSmallScreen ? 2 : 4),
                          ],
                          Text(
                            isDiscounted ? '€${product.salePrice}' : '€${product.price}',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 11 : 15,
                              fontWeight: FontWeight.bold,
                              color: isDiscounted ? Colors.red : Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartSection() {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _buildCartHeader(),
          Expanded(
            child: _cartItems.isEmpty ? _buildEmptyCart() : _buildCartList(),
          ),
          _buildCartSummary(),
          _buildCheckoutButton(),
          if (isSmallScreen && !_isCartExpanded)
            _buildExpandButton(),
        ],
      ),
    );
  }

  Widget _buildCartHeader() {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: isSmallScreen ? 4 : 8),
      decoration: BoxDecoration(
        color: Colors.green[600],
      ),
      child: Row(
        children: [
          Icon(Icons.shopping_cart, color: Colors.white, size: isSmallScreen ? 14 : 18),
          SizedBox(width: isSmallScreen ? 4 : 6),
          Expanded(
            child: Text(
              AppLocalizations.get('cart'),
              style: TextStyle(
                color: Colors.white,
                fontSize: isSmallScreen ? 13 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 6 : 8, vertical: isSmallScreen ? 1 : 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(isSmallScreen ? 6 : 10),
            ),
            child: Text(
              '${_cartItems.fold(0, (sum, item) => sum + item.quantity)} 件',
              style: TextStyle(
                color: Colors.green[600],
                fontWeight: FontWeight.bold,
                fontSize: isSmallScreen ? 10 : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final screenHeight = MediaQuery.of(context).size.height;
    final iconSize = isSmallScreen ? (screenHeight < 600 ? 50.0 : 70.0) : 80.0;

    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 16 : 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_basket_outlined,
                size: iconSize,
                color: Colors.grey[300],
              ),
              SizedBox(height: isSmallScreen ? 12 : 16),
              Text(
                '购物车为空',
                style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 18,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: isSmallScreen ? 6 : 8),
              Text(
                '扫码或搜索添加商品',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartList() {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    return ListView.separated(
      padding: EdgeInsets.all(isSmallScreen ? 4 : 8),
      itemCount: _cartItems.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        return _buildCartItem(_cartItems[index]);
      },
    );
  }

  Widget _buildCartItem(CartItem item) {
    final product = item.product;
    final subtotal = double.parse(product.price) * item.quantity;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Padding(
      padding: EdgeInsets.all(isSmallScreen ? 3 : 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (product.images.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(isSmallScreen ? 6 : 8),
                  child: CachedNetworkImage(
                    imageUrl: product.images.first.src,
                    width: isSmallScreen ? 32 : 45,
                    height: isSmallScreen ? 32 : 45,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      width: isSmallScreen ? 32 : 45,
                      height: isSmallScreen ? 32 : 45,
                      color: Colors.grey[200],
                    ),
                    errorWidget: (_, __, ___) => Container(
                      width: isSmallScreen ? 32 : 45,
                      height: isSmallScreen ? 32 : 45,
                      color: Colors.grey[200],
                      child: Icon(Icons.image_not_supported, size: isSmallScreen ? 16 : 20),
                    ),
                  ),
                )
              else
                Container(
                  width: isSmallScreen ? 32 : 45,
                  height: isSmallScreen ? 32 : 45,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(isSmallScreen ? 6 : 8),
                  ),
                  child: Icon(Icons.inventory_2, size: isSmallScreen ? 16 : 20, color: Colors.grey),
                ),
              SizedBox(width: isSmallScreen ? 5 : 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 11 : 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 3 : 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(isSmallScreen ? 2 : 3),
                        border: Border.all(color: Colors.blue[200]!, width: 1),
                      ),
                      child: Text(
                        'SKU: ${product.sku}',
                        style: TextStyle(
                          color: Colors.blue[800],
                          fontSize: isSmallScreen ? 8 : 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '€${product.price}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: isSmallScreen ? 9 : 11,
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 4 : 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(isSmallScreen ? 4 : 6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: item.quantity > 1 ? () => _updateQuantity(item, -1) : null,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 6 : 10,
                          vertical: isSmallScreen ? 3 : 6,
                        ),
                        child: Text(
                          '-',
                          style: TextStyle(
                            color: item.quantity > 1 ? Colors.black : Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 11 : 14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: isSmallScreen ? 24 : 32,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: isSmallScreen ? 11 : 14,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _updateQuantity(item, 1),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 6 : 10,
                          vertical: isSmallScreen ? 3 : 6,
                        ),
                        child: Text(
                          '+',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 11 : 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '€${subtotal.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                      fontSize: isSmallScreen ? 11 : 14,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _removeFromCart(item),
                    child: Text(
                      '删除',
                      style: TextStyle(
                        color: Colors.red[400],
                        fontSize: isSmallScreen ? 8 : 10,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartSummary() {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final subtotal = _cartItems.fold(
      0.0,
      (sum, item) => sum + double.parse(item.product.price) * item.quantity,
    );
    final total = subtotal;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 8, vertical: 0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          _buildSummaryRow('商品小计', '€${subtotal.toStringAsFixed(2)}', isSmallScreen),
          _buildSummaryRow('折扣', '€0.00', isSmallScreen),
          Divider(height: isSmallScreen ? 1 : 2),
          _buildSummaryRow(
            '合计',
            '€${total.toStringAsFixed(2)}',
            isSmallScreen,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, bool isSmallScreen, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 0.5 : 1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isSmallScreen ? (isTotal ? 11 : 9) : (isTotal ? 13 : 11),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.black87 : Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isSmallScreen ? (isTotal ? 13 : 9) : (isTotal ? 15 : 11),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green[700] : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildCheckoutButton() {
    final total = _cartItems.fold(
      0.0,
      (sum, item) => sum + double.parse(item.product.price) * item.quantity,
    );
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 8, vertical: isSmallScreen ? 1 : 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '合计',
                style: TextStyle(
                  fontSize: isSmallScreen ? 9 : 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '€${total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: isSmallScreen ? 13 : 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 1 : 4),
          SizedBox(
            width: double.infinity,
            height: isSmallScreen ? 26 : 40,
            child: ElevatedButton(
              onPressed: _cartItems.isEmpty ? null : _showCheckoutDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[300],
                disabledForegroundColor: Colors.grey,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(isSmallScreen ? 4 : 8),
                ),
              ),
              child: Text(
                '立即结账',
                style: TextStyle(
                  fontSize: isSmallScreen ? 9 : 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _isCartExpanded = true;
          });
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fullscreen, size: 18, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Text(
              '点击展开购物车',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullScreenCart() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isCartExpanded = false;
        });
      },
      child: Container(
        color: Colors.black54,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              constraints: const BoxConstraints(maxHeight: 500),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildCartHeader(),
                  Expanded(
                    child: _cartItems.isEmpty ? _buildEmptyCart() : _buildCartList(),
                  ),
                  _buildCartSummary(),
                  _buildCheckoutButton(),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border(top: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isCartExpanded = false;
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.fullscreen_exit, size: 18, color: Colors.grey[600]),
                          const SizedBox(width: 8),
                          Text(
                            '点击关闭',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _searchProducts() async {
    final searchTerm = _searchController.text.trim();
    if (searchTerm.isEmpty) return;

    final provider = context.read<AppProvider>();
    await provider.searchProducts(searchTerm);

    setState(() {
      _searchResults = provider.products;
    });

    if (_searchResults.isEmpty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.get('productNotFoundMsg')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _addToCart(Product product) {
    if (product.stockQuantity != null && product.stockQuantity! <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('该商品已缺货'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      final existingIndex = _cartItems.indexWhere((item) => item.product.id == product.id);
      if (existingIndex != -1) {
        final item = _cartItems[existingIndex];
        if (product.stockQuantity != null && item.quantity + 1 > product.stockQuantity!) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('库存不足，当前库存: ${product.stockQuantity}'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        _cartItems[existingIndex].quantity++;
      } else {
        _cartItems.add(CartItem(product: product, quantity: 1));
      }
      _searchResults.clear();
      _searchController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已添加: ${product.name}'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _updateQuantity(CartItem item, int delta) {
    setState(() {
      final index = _cartItems.indexOf(item);
      if (index != -1) {
        final newQuantity = item.quantity + delta;
        if (newQuantity <= 0) {
          _cartItems.removeAt(index);
        } else {
          final product = item.product;
          if (product.stockQuantity != null && newQuantity > product.stockQuantity!) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('库存不足，当前库存: ${product.stockQuantity}'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
          _cartItems[index].quantity = newQuantity;
        }
      }
    });
  }

  void _removeFromCart(CartItem item) {
    setState(() {
      _cartItems.remove(item);
    });
  }

  void _clearCart() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清空购物车'),
        content: const Text('确定要清空购物车吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _cartItems.clear());
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('清空'),
          ),
        ],
      ),
    );
  }

  void _showCheckoutDialog() {
    final total = _cartItems.fold(
      0.0,
      (sum, item) => sum + double.parse(item.product.price) * item.quantity,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认结账'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCheckoutRow('商品数量', '${_cartItems.fold(0, (sum, item) => sum + item.quantity)} 件'),
            const Divider(),
            _buildCheckoutRow('应收金额', '€${total.toStringAsFixed(2)}', isTotal: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _completeCheckout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('确认支付'),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 24 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green[700] : null,
            ),
          ),
        ],
      ),
    );
  }

  void _completeCheckout() {
    setState(() {
      _cartItems.clear();
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              size: 80,
              color: Colors.green[600],
            ),
            const SizedBox(height: 16),
            const Text(
              '支付成功！',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}
