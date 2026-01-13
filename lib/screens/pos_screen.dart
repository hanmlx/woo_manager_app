import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
  final TextEditingController _quantityController = TextEditingController();

  List<Product> _cartProducts = [];
  Product? _selectedProduct;
  double _totalAmount = 0.0;

  @override
  void dispose() {
    _searchController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.get('posCheckout')),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _cartProducts.isEmpty
                ? null
                : () => _confirmClearCart(),
            tooltip: AppLocalizations.get('clear'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          if (_selectedProduct != null) _buildProductDetail(),
          Expanded(
            child: _cartProducts.isEmpty
                ? _buildEmptyCart()
                : _buildCartList(),
          ),
          _buildCheckoutBar(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppLocalizations.get('searchProduct'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchProduct(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: _searchProduct,
            icon: const Icon(Icons.search),
          ),
        ],
      ),
    );
  }

  Widget _buildProductDetail() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green[50],
        border: Border.all(color: Colors.green, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _selectedProduct!.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '€${_selectedProduct!.price}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const Divider(),
          Text('SKU: ${_selectedProduct!.sku}'),
          Text('${AppLocalizations.get('stockQuantity')}: ${_selectedProduct!.stockQuantity?.toString() ?? 'N/A'}'),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(AppLocalizations.get('quantityColon'), style: const TextStyle(fontSize: 16)),
              SizedBox(
                width: 80,
                child: TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _addToCart(),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(AppLocalizations.get('addToCartBtn')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartList() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _cartProducts.length,
      itemBuilder: (context, index) {
        final cartItem = _cartProducts[index];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.inventory_2),
            ),
            title: Text(cartItem.name),
            subtitle: Text(
              'SKU: ${cartItem.sku} | €${cartItem.price} x ${_getQuantity(cartItem)}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '€${_getSubtotal(cartItem)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle, color: Colors.red),
                  onPressed: () => _removeFromCart(cartItem),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            '购物车为空',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '搜索商品或扫码添加商品',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '总计',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '€$_totalAmount',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _cartProducts.isEmpty ? null : _checkout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  '结账',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _searchProduct() async {
    final searchTerm = _searchController.text.trim();
    if (searchTerm.isEmpty) return;

    final provider = context.read<AppProvider>();
    await provider.searchProducts(searchTerm);

    if (provider.products.isNotEmpty) {
      setState(() {
        _selectedProduct = provider.products.first;
        _quantityController.text = '1';
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.get('productNotFoundMsg')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _addToCart() {
    if (_selectedProduct == null) return;

    final quantity = int.tryParse(_quantityController.text) ?? 1;
    if (quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.get('quantityMustBePositive')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 检查库存
    if (_selectedProduct!.stockQuantity != null &&
        _selectedProduct!.stockQuantity! < quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.get('insufficientStock')}${_selectedProduct!.stockQuantity}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _cartProducts.add(_selectedProduct!);
      _totalAmount += double.parse(_selectedProduct!.price) * quantity;
      _selectedProduct = null;
      _searchController.clear();
      _quantityController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.get('addedToCart')),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _removeFromCart(Product product) {
    setState(() {
      _cartProducts.remove(product);
      _totalAmount -= double.parse(product.price);
    });
  }

  void _confirmClearCart() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.get('confirmClearCart')),
        content: Text(AppLocalizations.get('confirmClearCartMsg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.get('cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _cartProducts.clear();
                _totalAmount = 0;
              });
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppLocalizations.get('clear')),
          ),
        ],
      ),
    );
  }

  void _checkout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.get('confirmCheckout')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${AppLocalizations.get('productCount')}${_cartProducts.length}'),
            Text('${AppLocalizations.get('totalAmount')}\$_totalAmount'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.get('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _completeCheckout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text(
              AppLocalizations.get('confirm'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _completeCheckout() {
    setState(() {
      _cartProducts.clear();
      _totalAmount = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.get('checkoutSuccess')),
        backgroundColor: Colors.green,
      ),
    );
  }

  int _getQuantity(Product product) {
    return _cartProducts.where((p) => p.id == product.id).length;
  }

  double _getSubtotal(Product product) {
    return double.parse(product.price) * _getQuantity(product);
  }
}
