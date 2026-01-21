import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../services/scan_gun_service.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScanGunService _scanGunService = ScanGunService.instance;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _enableScanGunListener();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _disableScanGunListener();
    super.dispose();
  }

  /// 启用扫码枪监听
  void _enableScanGunListener() {
    _scanGunService.enable(
      onScanComplete: (barcode) {
        _handleScanGunSearch(barcode);
      },
    );
  }

  /// 禁用扫码枪监听
  void _disableScanGunListener() {
    _scanGunService.disable();
  }

  /// 处理扫码枪搜索
  Future<void> _handleScanGunSearch(String barcode) async {
    setState(() {
      _isSearching = true;
    });

    await context.read<AppProvider>().searchProducts(barcode);

    if (mounted) {
      setState(() {
        _isSearching = false;
      });
    }
  }

  Future<void> _handleSearch() async {
    final searchTerm = _searchController.text.trim();
    if (searchTerm.isEmpty) return;

    setState(() {
      _isSearching = true;
    });

    await context.read<AppProvider>().searchProducts(searchTerm);

    if (mounted) {
      setState(() {
        _isSearching = false;
      });
    }
  }

  Future<void> _syncAllProducts() async {
    final success = await context.read<AppProvider>().syncAllProducts();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? '${AppLocalizations.get('syncProducts')}, ${context.read<AppProvider>().productsCount} ${AppLocalizations.get('products')}'
                : AppLocalizations.get('error')
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildSearchBar(),
          _buildActionButtons(),
          Expanded(
            child: Consumer<AppProvider>(
              builder: (context, appProvider, child) {
                if (appProvider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (appProvider.products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          appProvider.isOffline
                              ? AppLocalizations.get('offline')
                              : AppLocalizations.get('noProducts'),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (!appProvider.isOffline && appProvider.isConnected) ...[
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: _syncAllProducts,
                            icon: const Icon(Icons.sync),
                            label: Text(AppLocalizations.get('syncProducts')),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: appProvider.products.length,
                  itemBuilder: (context, index) {
                    return ProductCard(
                      product: appProvider.products[index],
                      onTap: () => _showProductDetails(appProvider.products[index]),
                    );
                  },
                );
              },
            ),
          ),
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
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: AppLocalizations.get('searchProduct'),
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<AppProvider>().searchProducts('');
                  },
                )
              : IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _isSearching ? null : _handleSearch,
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _handleSearch(),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isSearching ? null : _handleSearch,
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocalizations.get('refresh')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: appProvider.isLoading ? null : _syncAllProducts,
                  icon: const Icon(Icons.cloud_sync),
                  label: Text(AppLocalizations.get('syncData')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showProductDetails(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(AppLocalizations.get('id'), product.id.toString()),
              _buildDetailRow(AppLocalizations.get('sku'), product.sku),
              _buildDetailRow(AppLocalizations.get('ean'), product.globalUniqueId),
              _buildDetailRow(AppLocalizations.get('price'), '€${product.price}'),
              _buildDetailRow(AppLocalizations.get('stock'), product.stockQuantity?.toString() ?? 'N/A'),
              _buildDetailRow(AppLocalizations.get('status'), product.stockStatus),
              _buildDetailRow(AppLocalizations.get('type'), product.type),
              if (product.shortDescription.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('${AppLocalizations.get('description')}:', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(product.shortDescription),
              ],
            ],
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
}
