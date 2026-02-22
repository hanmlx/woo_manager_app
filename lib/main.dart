import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'services/storage_service.dart';
import 'screens/settings_screen.dart';
import 'screens/products_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/more_screen.dart';
import 'screens/store_selector_dialog.dart';
import 'utils/constants.dart';
import 'utils/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化存储服务
  final storageService = StorageService();
  await storageService.init();

  // 加载语言设置
  final languageCode = await storageService.getLanguage();
  if (languageCode != null && languageCode.isNotEmpty) {
    AppLocalizations.setLocale(languageCode);
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(storageService)..initialize(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(AppConstants.primaryColor),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ProductsScreen(),
    const OrdersScreen(),
    const MoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.jpeg',
              width: 40,
              height: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppLocalizations.get('appName'),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          _buildStoreSelector(),
          _buildConnectionStatus(),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _openSettings(context),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2),
            label: AppLocalizations.get('products'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: AppLocalizations.get('orders'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.more_horiz),
            selectedIcon: const Icon(Icons.more_vert),
            label: AppLocalizations.get('more'),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreSelector() {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        if (!appProvider.hasStores) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: InkWell(
            onTap: () => _openStoreSelector(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.store, size: 16, color: Colors.blue[700]),
                  const SizedBox(width: 6),
                  Text(
                    appProvider.currentStoreName,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Icon(Icons.arrow_drop_down, size: 16, color: Colors.blue[700]),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildConnectionStatus() {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Chip(
            label: Text(
              _getConnectionStatusText(appProvider.connectionStatus),
              style: const TextStyle(fontSize: 12),
            ),
            backgroundColor: _getStatusColor(appProvider.connectionStatus),
            labelStyle: const TextStyle(color: Colors.white),
            avatar: _getStatusIcon(appProvider.connectionStatus),
          ),
        );
      },
    );
  }

  String _getConnectionStatusText(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.connected:
        return AppLocalizations.get('connected');
      case ConnectionStatus.offline:
        return AppLocalizations.get('offline');
      default:
        return AppLocalizations.get('disconnected');
    }
  }

  Color _getStatusColor(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.connected:
        return Colors.green;
      case ConnectionStatus.offline:
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  Widget _getStatusIcon(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.connected:
        return const Icon(Icons.wifi, size: 16, color: Colors.white);
      case ConnectionStatus.offline:
        return const Icon(Icons.cloud_off, size: 16, color: Colors.white);
      default:
        return const Icon(Icons.error, size: 16, color: Colors.white);
    }
  }

  void _openStoreSelector(BuildContext context) async {
    final storeId = await showDialog<String>(
      context: context,
      builder: (context) => const StoreSelectorDialog(),
    );

    if (storeId != null) {
      final appProvider = context.read<AppProvider>();
      await appProvider.switchStore(storeId);
    }
  }

  void _openSettings(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }
}
