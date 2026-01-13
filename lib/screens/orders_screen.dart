import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/order.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _selectedStatus = 'any';

  Future<void> _loadOrders() async {
    await context.read<AppProvider>().loadOrders(status: _selectedStatus);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AppProvider>().isConnected) {
        _loadOrders();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildStatusFilter(),
        Expanded(
          child: Consumer<AppProvider>(
            builder: (context, appProvider, child) {
              if (appProvider.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (appProvider.orders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.get('noOrders'),
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (!appProvider.isConnected) ...[
                        const SizedBox(height: 8),
                        Text(AppLocalizations.get('pleaseConnect')),
                      ],
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: appProvider.orders.length,
                itemBuilder: (context, index) {
                  return _buildOrderCard(appProvider.orders[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.get('orderStatus'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.orderStatuses.map((status) {
              return FilterChip(
                label: Text(AppConstants.orderStatusLabels[status] ?? status),
                selected: _selectedStatus == status,
                onSelected: (selected) {
                  setState(() {
                    _selectedStatus = status;
                  });
                  _loadOrders();
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(order.status),
          child: Text(
            '#${order.id.toString().substring(order.id.toString().length - 4)}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          '${AppLocalizations.get('orderNumberSign')}${order.id}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${AppLocalizations.get('customerColon')}${order.customerName}'),
            Text('${AppLocalizations.get('emailColon')}${order.billing.email}'),
            const SizedBox(height: 4),
            Row(
              children: [
                Chip(
                  label: Text(
                    AppConstants.orderStatusLabels[order.status] ?? order.status,
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(order.status).withOpacity(0.2),
                ),
                const SizedBox(width: 8),
                Text(
                  '€${order.total}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(AppConstants.successColor),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${order.dateCreated.year}-${order.dateCreated.month.toString().padLeft(2, '0')}-${order.dateCreated.day.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        onTap: () => _showOrderDetails(order),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(AppConstants.successColor);
      case 'pending':
        return const Color(AppConstants.warningColor);
      case 'processing':
        return const Color(AppConstants.infoColor);
      case 'cancelled':
      case 'refunded':
      case 'failed':
        return const Color(AppConstants.errorColor);
      default:
        return Colors.grey;
    }
  }

  void _showOrderDetails(Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${AppLocalizations.get('orderNumberSign')}${order.id}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(AppLocalizations.get('orderNumber'), '#${order.id}'),
              _buildDetailRow(AppLocalizations.get('status'), AppConstants.orderStatusLabels[order.status] ?? order.status),
              _buildDetailRow(AppLocalizations.get('totalPrice'), '€${order.total}'),
              _buildDetailRow(AppLocalizations.get('customerName'), order.customerName),
              _buildDetailRow(AppLocalizations.get('email'), order.billing.email),
              _buildDetailRow(AppLocalizations.get('phone'), order.billing.phone),
              _buildDetailRow(AppLocalizations.get('createdAt'), order.dateCreated.toString().substring(0, 19)),
              _buildDetailRow(AppLocalizations.get('paymentMethod'), order.paymentMethodTitle),
              if (order.lineItems.isNotEmpty) ...[
                const Divider(),
                Text('${AppLocalizations.get('products')}:', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                ...order.lineItems.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text('${item.name} x${item.quantity}'),
                      const Spacer(),
                      Text('€${item.total}'),
                    ],
                  ),
                )),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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
