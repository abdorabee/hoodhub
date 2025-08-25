import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/order_provider.dart';
import '../../../core/models/order_model.dart';
import '../../../core/theme/app_theme.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.neutralBackground,
      appBar: AppBar(
        title: const Text('Earnings'),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Consumer2<AuthProvider, OrderProvider>(
        builder: (context, authProvider, orderProvider, _) {
          final deliveredOrders = orderProvider.courierOrders
              .where((order) => order.status == OrderStatus.delivered)
              .toList();

          final totalEarnings = deliveredOrders.fold<double>(
            0.0,
            (sum, order) => sum + (order.deliveryFee * 0.8), // 80% commission
          );

          final todayEarnings = deliveredOrders
              .where((order) => _isToday(order.updatedAt))
              .fold<double>(
                0.0,
                (sum, order) => sum + (order.deliveryFee * 0.8),
              );

          final thisWeekEarnings = deliveredOrders
              .where((order) => _isThisWeek(order.updatedAt))
              .fold<double>(
                0.0,
                (sum, order) => sum + (order.deliveryFee * 0.8),
              );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Earnings Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildEarningsCard(
                        context,
                        'Today',
                        '\$${todayEarnings.toStringAsFixed(2)}',
                        Icons.today,
                        AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildEarningsCard(
                        context,
                        'This Week',
                        '\$${thisWeekEarnings.toStringAsFixed(2)}',
                        Icons.date_range,
                        AppTheme.secondaryYellow,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Total Earnings Card
                _buildEarningsCard(
                  context,
                  'Total Earnings',
                  '\$${totalEarnings.toStringAsFixed(2)}',
                  Icons.account_balance_wallet,
                  AppTheme.success,
                  isLarge: true,
                ),
                
                const SizedBox(height: 24),
                
                // Statistics
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statistics',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildStatRow('Total Deliveries', '${deliveredOrders.length}'),
                        _buildStatRow('Average per Delivery', deliveredOrders.isNotEmpty 
                            ? '\$${(totalEarnings / deliveredOrders.length).toStringAsFixed(2)}'
                            : '\$0.00'),
                        _buildStatRow('Completion Rate', '95%'), // Mock data
                        _buildStatRow('Rating', '4.8 ⭐'), // Mock data
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Recent Deliveries
                Text(
                  'Recent Deliveries',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                if (deliveredOrders.isEmpty)
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.delivery_dining_outlined,
                              size: 48,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No deliveries completed yet',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ...deliveredOrders.take(5).map((order) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildDeliveryItem(context, order),
                  )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEarningsCard(
    BuildContext context,
    String title,
    String amount,
    IconData icon,
    Color color, {
    bool isLarge = false,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(isLarge ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: color,
                  size: isLarge ? 28 : 24,
                ),
                const Spacer(),
                if (isLarge)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Available',
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: isLarge ? 12 : 8),
            Text(
              amount,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: isLarge ? 32 : 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryItem(BuildContext context, OrderModel order) {
    final earnings = order.deliveryFee * 0.8;
    
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.check_circle,
                color: AppTheme.success,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order.id.substring(0, 8)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    DateFormat('MMM dd, hh:mm a').format(order.updatedAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '+\$${earnings.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.success,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool _isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return date.isAfter(startOfWeek.subtract(const Duration(days: 1)));
  }
}
