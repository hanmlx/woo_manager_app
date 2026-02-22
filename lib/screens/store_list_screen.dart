import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/store_config.dart';
import '../utils/app_localizations.dart';
import 'add_store_screen.dart';
import 'edit_store_screen.dart';

class StoreListScreen extends StatefulWidget {
  const StoreListScreen({super.key});

  @override
  State<StoreListScreen> createState() => _StoreListScreenState();
}

class _StoreListScreenState extends State<StoreListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.get('manageStores')),
      ),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          if (!appProvider.hasStores) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.storefront_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.get('noStores'),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _openAddStore(context),
                    icon: const Icon(Icons.add),
                    label: Text(AppLocalizations.get('addStore')),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: appProvider.stores.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final store = appProvider.stores[index];
              final isCurrentStore = store.id == appProvider.currentStoreId;
              final productsCount = appProvider.storageService.getProductsCountForStore(store.id);

              return _buildStoreCard(
                context,
                appProvider,
                store,
                isCurrentStore,
                productsCount,
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddStore(context),
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.get('addStore')),
      ),
    );
  }

  Widget _buildStoreCard(
    BuildContext context,
    AppProvider appProvider,
    StoreConfig store,
    bool isCurrentStore,
    int productsCount,
  ) {
    return Card(
      elevation: isCurrentStore ? 4 : 1,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: isCurrentStore
                  ? Colors.green.withOpacity(0.2)
                  : Colors.blue.withOpacity(0.1),
              radius: 28,
              child: Icon(
                isCurrentStore ? Icons.check_circle : Icons.store,
                color: isCurrentStore ? Colors.green : Colors.blue,
                size: 28,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    store.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: isCurrentStore ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                ),
                if (isCurrentStore)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '当前',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '$productsCount ${AppLocalizations.get('products')}',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.link, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          store.url,
                          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          ButtonBar(
            children: [
              if (!isCurrentStore)
                TextButton.icon(
                  onPressed: () => _switchToStore(context, store.id),
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(AppLocalizations.get('switchTo')),
                ),
              TextButton.icon(
                onPressed: () => _openEditStore(context, store),
                icon: const Icon(Icons.edit),
                label: Text(AppLocalizations.get('edit')),
              ),
              if (!isCurrentStore)
                TextButton.icon(
                  onPressed: () => _deleteStore(context, store),
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: Text(
                    AppLocalizations.get('delete'),
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _openAddStore(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddStoreScreen()),
    );
  }

  void _openEditStore(BuildContext context, StoreConfig store) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditStoreScreen(store: store)),
    );
  }

  void _switchToStore(BuildContext context, String storeId) async {
    final appProvider = context.read<AppProvider>();
    final success = await appProvider.switchStore(storeId);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.get('switchedToStore')),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(appProvider.errorMessage ?? AppLocalizations.get('switchFailed')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _deleteStore(BuildContext context, StoreConfig store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.get('confirmDelete')),
        content: Text('${AppLocalizations.get('deleteStoreConfirm')}: ${store.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.get('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final appProvider = context.read<AppProvider>();
      final success = await appProvider.deleteStore(store.id);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.get('storeDeleted')),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(appProvider.errorMessage ?? AppLocalizations.get('deleteFailed')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
