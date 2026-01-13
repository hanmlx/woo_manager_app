import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 产品图片
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: product.images.isNotEmpty
                    ? Image.network(
                        product.images.first.src,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 60,
                            height: 60,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image, color: Colors.grey),
                          );
                        },
                      )
                    : Container(
                        width: 60,
                        height: 60,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image, color: Colors.grey),
                      ),
              ),
              const SizedBox(width: 16),
              // 产品信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Chip(
                          label: Text(product.sku.isNotEmpty ? product.sku : 'No SKU'),
                          backgroundColor: Colors.blue[50],
                          labelStyle: const TextStyle(fontSize: 11),
                        ),
                        if (product.globalUniqueId.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Chip(
                            label: Text(product.globalUniqueId),
                            backgroundColor: Colors.green[50],
                            labelStyle: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '€${product.price}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.inventory,
                          size: 16,
                          color: _getStockColor(product.stockStatus),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          product.stockQuantity?.toString() ?? 'N/A',
                          style: TextStyle(
                            color: _getStockColor(product.stockStatus),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // 箭头
              Icon(
                Icons.chevron_right,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStockColor(String status) {
    switch (status.toLowerCase()) {
      case 'instock':
        return Colors.green;
      case 'outofstock':
        return Colors.red;
      case 'onbackorder':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
