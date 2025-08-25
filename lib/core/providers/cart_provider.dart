import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;
  String? specialInstructions;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.specialInstructions,
  });

  double get totalPrice => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  String? _currentStoreId;

  Map<String, CartItem> get items => Map.unmodifiable(_items);
  String? get currentStoreId => _currentStoreId;
  
  int get itemCount => _items.length;
  int get totalQuantity => _items.values.fold(0, (sum, item) => sum + item.quantity);
  
  double get subtotal => _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get deliveryFee => _items.isEmpty ? 0.0 : 2.99; // Fixed delivery fee
  double get total => subtotal + deliveryFee;

  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  List<CartItem> get cartItems => _items.values.toList();

  void addItem(ProductModel product, {int quantity = 1}) {
    // Check if adding from different store
    if (_currentStoreId != null && _currentStoreId != product.storeId) {
      // Clear cart if switching stores
      _items.clear();
    }
    
    _currentStoreId = product.storeId;

    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(
        product: product,
        quantity: quantity,
      );
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    if (_items.isEmpty) {
      _currentStoreId = null;
    }
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    if (_items.containsKey(productId)) {
      if (quantity <= 0) {
        removeItem(productId);
      } else {
        _items[productId]!.quantity = quantity;
        notifyListeners();
      }
    }
  }

  void updateSpecialInstructions(String productId, String? instructions) {
    if (_items.containsKey(productId)) {
      _items[productId]!.specialInstructions = instructions;
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    _currentStoreId = null;
    notifyListeners();
  }

  List<OrderItem> getOrderItems() {
    return _items.values.map((cartItem) {
      return OrderItem(
        productId: cartItem.product.id,
        productName: cartItem.product.name,
        productImageUrl: cartItem.product.imageUrl,
        price: cartItem.product.price,
        quantity: cartItem.quantity,
        specialInstructions: cartItem.specialInstructions,
      );
    }).toList();
  }

  bool canAddFromStore(String storeId) {
    return _currentStoreId == null || _currentStoreId == storeId;
  }

  String get formattedSubtotal => '\$${subtotal.toStringAsFixed(2)}';
  String get formattedDeliveryFee => '\$${deliveryFee.toStringAsFixed(2)}';
  String get formattedTotal => '\$${total.toStringAsFixed(2)}';
}
