import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/app_localizations.dart';
import 'customers_screen.dart';
import 'pos_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // POS 功能
          _buildMenuCard(
            context,
            icon: Icons.point_of_sale,
            title: AppLocalizations.get('posCheckout'),
            subtitle: AppLocalizations.get('quickCheckout'),
            color: Colors.green,
            onTap: () => _openPOS(context),
          ),
          const SizedBox(height: 16),

          // 客户管理
          _buildMenuCard(
            context,
            icon: Icons.people,
            title: AppLocalizations.get('customerManagement'),
            subtitle: AppLocalizations.get('viewManageCustomers'),
            color: Colors.blue,
            onTap: () => _openCustomers(context),
          ),
          const SizedBox(height: 16),

          // 其他功能占位符（可以后续添加）
          _buildMenuCard(
            context,
            icon: Icons.analytics,
            title: AppLocalizations.get('salesStatistics'),
            subtitle: AppLocalizations.get('viewSalesReports'),
            color: Colors.purple,
            onTap: () => _showComingSoon(context),
          ),
          const SizedBox(height: 16),

          _buildMenuCard(
            context,
            icon: Icons.settings,
            title: AppLocalizations.get('settings'),
            subtitle: AppLocalizations.get('configureApp'),
            color: Colors.grey,
            onTap: () => _openSettings(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey[400],
        ),
        onTap: onTap,
      ),
    );
  }

  void _openPOS(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const POSScreen()),
    );
  }

  void _openCustomers(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CustomersScreen()),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.get('featureComingSoon')),
        backgroundColor: Colors.orange,
      ),
    );
  }
}
