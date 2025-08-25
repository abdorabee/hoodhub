import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/order_model.dart';
import '../../../core/theme/app_theme.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order #${order.id.substring(0, 8)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _buildStatusChip(order.status),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Order Date
              Text(
                DateFormat('MMM dd, yyyy • hh:mm a').format(order.createdAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Order Items Summary
              Text(
                '${order.totalItems} items',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              
              const SizedBox(height: 4),
              
              // First few items
              Text(
                order.items.take(2).map((item) => item.productName).join(', ') +
                    (order.items.length > 2 ? '...' : ''),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 12),
              
              // Order Total and Action
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.formattedTotal,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                  if (order.status == OrderStatus.delivered)
                    TextButton(
                      onPressed: () {
                        // TODO: Implement reorder functionality
                      },
                      child: const Text('Reorder'),
                    )
                  else if (order.status != OrderStatus.cancelled)
                    TextButton(
                      onPressed: onTap,
                      child: const Text('Track Order'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(OrderStatus status) {
    Color backgroundColor;
    Color textColor;
    
    switch (status) {
      case OrderStatus.pending:
        backgroundColor = AppTheme.warning.withOpacity(0.1);
        textColor = AppTheme.warning;
        break;
      case OrderStatus.accepted:
      case OrderStatus.preparing:
        backgroundColor = AppTheme.primaryGreen.withOpacity(0.1);
        textColor = AppTheme.primaryGreen;
        break;
      case OrderStatus.pickedUp:
      case OrderStatus.onTheWay:
        backgroundColor = AppTheme.secondaryYellow.withOpacity(0.1);
        textColor = AppTheme.warning;
        break;
      case OrderStatus.delivered:
        backgroundColor = AppTheme.success.withOpacity(0.1);
        textColor = AppTheme.success;
        break;
      case OrderStatus.cancelled:
        backgroundColor = AppTheme.error.withOpacity(0.1);
        textColor = AppTheme.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
