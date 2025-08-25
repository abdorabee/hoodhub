import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/cart_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/order_provider.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Address? _selectedAddress;
  final _specialInstructionsController = TextEditingController();
  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _specialInstructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.neutralBackground,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer3<CartProvider, AuthProvider, OrderProvider>(
        builder: (context, cartProvider, authProvider, orderProvider, _) {
          if (cartProvider.isEmpty) {
            return const Center(
              child: Text('Your cart is empty'),
            );
          }

          final user = authProvider.user;
          if (user == null) {
            return const Center(
              child: Text('Please log in to continue'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Delivery Address Section
                _buildSectionCard(
                  title: 'Delivery Address',
                  child: Column(
                    children: [
                      if (user.addresses.isEmpty)
                        _buildAddAddressButton()
                      else
                        ...user.addresses.map((address) => _buildAddressOption(address)),
                      
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _showAddAddressDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add New Address'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Order Items Section
                _buildSectionCard(
                  title: 'Order Items',
                  child: Column(
                    children: cartProvider.cartItems.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.quantity}x ${item.product.name}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              '\$${item.totalPrice.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // Special Instructions Section
                _buildSectionCard(
                  title: 'Special Instructions',
                  child: TextField(
                    controller: _specialInstructionsController,
                    decoration: const InputDecoration(
                      hintText: 'Any special requests for your order?',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ),

                const SizedBox(height: 16),

                // Order Summary Section
                _buildSectionCard(
                  title: 'Order Summary',
                  child: Column(
                    children: [
                      _buildSummaryRow('Subtotal', cartProvider.formattedSubtotal),
                      _buildSummaryRow('Delivery Fee', cartProvider.formattedDeliveryFee),
                      const Divider(),
                      _buildSummaryRow(
                        'Total',
                        cartProvider.formattedTotal,
                        isTotal: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Place Order Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedAddress != null && !_isPlacingOrder
                        ? _placeOrder
                        : null,
                    child: _isPlacingOrder
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text('Place Order • ${cartProvider.formattedTotal}'),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Card(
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
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildAddressOption(Address address) {
    final isSelected = _selectedAddress?.id == address.id;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? AppTheme.primaryGreen : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: RadioListTile<Address>(
        value: address,
        groupValue: _selectedAddress,
        onChanged: (value) {
          setState(() {
            _selectedAddress = value;
          });
        },
        title: Text(
          address.label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          address.fullAddress,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        activeColor: AppTheme.primaryGreen,
      ),
    );
  }

  Widget _buildAddAddressButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.location_on_outlined,
            size: 32,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            'No delivery address found',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Please add a delivery address to continue',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  )
                : Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: isTotal
                ? Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  )
                : Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddAddressDialog() {
    final labelController = TextEditingController();
    final streetController = TextEditingController();
    final cityController = TextEditingController();
    final stateController = TextEditingController();
    final zipController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Delivery Address'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                decoration: const InputDecoration(
                  labelText: 'Label (e.g., Home, Work)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: streetController,
                decoration: const InputDecoration(
                  labelText: 'Street Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: stateController,
                      decoration: const InputDecoration(
                        labelText: 'State',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: zipController,
                      decoration: const InputDecoration(
                        labelText: 'ZIP Code',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (labelController.text.isNotEmpty &&
                  streetController.text.isNotEmpty &&
                  cityController.text.isNotEmpty) {
                _addAddress(
                  labelController.text,
                  streetController.text,
                  cityController.text,
                  stateController.text,
                  zipController.text,
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Add Address'),
          ),
        ],
      ),
    );
  }

  Future<void> _addAddress(
    String label,
    String street,
    String city,
    String state,
    String zipCode,
  ) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    
    if (user != null) {
      final newAddress = Address(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        label: label,
        street: street,
        city: city,
        state: state,
        zipCode: zipCode,
        latitude: 0.0, // TODO: Get from geocoding
        longitude: 0.0, // TODO: Get from geocoding
        isDefault: user.addresses.isEmpty,
      );

      final updatedAddresses = [...user.addresses, newAddress];
      await authProvider.updateProfile(addresses: updatedAddresses);
      
      setState(() {
        _selectedAddress = newAddress;
      });
    }
  }

  Future<void> _placeOrder() async {
    if (_selectedAddress == null) return;

    setState(() {
      _isPlacingOrder = true;
    });

    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    final orderId = await orderProvider.createOrder(
      userId: authProvider.user!.id,
      storeId: cartProvider.currentStoreId!,
      items: cartProvider.getOrderItems(),
      subtotal: cartProvider.subtotal,
      deliveryFee: cartProvider.deliveryFee,
      deliveryAddress: _selectedAddress!,
      specialInstructions: _specialInstructionsController.text.trim().isEmpty
          ? null
          : _specialInstructionsController.text.trim(),
    );

    setState(() {
      _isPlacingOrder = false;
    });

    if (orderId != null && mounted) {
      cartProvider.clearCart();
      context.go('/order/$orderId');
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to place order. Please try again.'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }
}
