import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/order_provider.dart';
import '../../../core/theme/app_theme.dart';
import 'available_orders_screen.dart';
import 'my_deliveries_screen.dart';
import 'earnings_screen.dart';

class CourierMainScreen extends StatefulWidget {
  const CourierMainScreen({super.key});

  @override
  State<CourierMainScreen> createState() => _CourierMainScreenState();
}

class _CourierMainScreenState extends State<CourierMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const AvailableOrdersScreen(),
    const MyDeliveriesScreen(),
    const EarningsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      
      if (authProvider.user != null) {
        if (_currentIndex == 0) {
          orderProvider.loadAvailableOrders();
        } else if (_currentIndex == 1) {
          orderProvider.loadCourierOrders(authProvider.user!.id);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          
          // Load data when switching tabs
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          final orderProvider = Provider.of<OrderProvider>(context, listen: false);
          
          if (authProvider.user != null) {
            if (index == 0) {
              orderProvider.loadAvailableOrders();
            } else if (index == 1) {
              orderProvider.loadCourierOrders(authProvider.user!.id);
            }
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryGreen,
        unselectedItemColor: AppTheme.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'Available',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.delivery_dining_outlined),
            activeIcon: Icon(Icons.delivery_dining),
            label: 'My Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet),
            label: 'Earnings',
          ),
        ],
      ),
    );
  }
}
