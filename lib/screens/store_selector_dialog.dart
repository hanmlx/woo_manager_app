import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/store_config.dart';
import '../utils/app_localizations.dart';

class StoreSelectorDialog extends StatelessWidget {
  const StoreSelectorDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 500),
        child: Consumer<AppProvider>(
          builder: (context, appProvider, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(context),
                _buildStoreList(context, appProvider),
                _buildFooter(context),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.store, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppLocalizations.get('selectStore'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreList(BuildContext context, AppProvider appProvider) {
    if (!appProvider.hasStores) {
      return Expanded(
        child: Center(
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
            ],
          ),
        ),
      );
    }

    return Expanded(
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: appProvider.stores.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final store = appProvider.stores[index];
          final isCurrentStore = store.id == appProvider.currentStoreId;

          return _buildStoreTile(context, appProvider, store, isCurrentStore);
        },
      ),
    );
  }

  Widget _buildStoreTile(
    BuildContext context,
    AppProvider appProvider,
    StoreConfig store,
    bool isCurrentStore,
  ) {
    final productsCount = appProvider.storageService.getProductsCountForStore(store.id);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isCurrentStore
            ? Colors.green.withOpacity(0.2)
            : Colors.blue.withOpacity(0.1),
        child: Icon(
          isCurrentStore ? Icons.check_circle : Icons.store,
          color: isCurrentStore ? Colors.green : Colors.blue,
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              store.name,
              style: TextStyle(
                fontWeight: isCurrentStore ? FontWeight.bold : FontWeight.normal,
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
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                '$productsCount ${AppLocalizations.get('products')}',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(width: 12),
              Icon(Icons.cloud, size: 14, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  store.url,
                  style: const TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
      onTap: () async {
        if (!isCurrentStore) {
          Navigator.pop(context, store.id);
        }
      },
      trailing: isCurrentStore
          ? null
          : IconButton(
              icon: const Icon(Icons.check, color: Colors.blue),
              onPressed: () => Navigator.pop(context, store.id),
            ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _openAddStore(context),
              icon: const Icon(Icons.add),
              label: Text(AppLocalizations.get('addStore')),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.get('cancel')),
            ),
          ),
        ],
      ),
    );
  }

  void _openAddStore(BuildContext context) {
    Navigator.pop(context);
    // 打开添加商店界面
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (context) => const AddStoreScreen()),
    // );
  }
}
