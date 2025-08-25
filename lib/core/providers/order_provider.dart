import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  List<OrderModel> _courierOrders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => _orders;
  List<OrderModel> get courierOrders => _courierOrders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<String?> createOrder({
    required String userId,
    required String storeId,
    required List<OrderItem> items,
    required double subtotal,
    required double deliveryFee,
    required Address deliveryAddress,
    String? specialInstructions,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final orderRef = FirebaseService.ordersCollection.doc();
      final order = OrderModel(
        id: orderRef.id,
        userId: userId,
        storeId: storeId,
        status: OrderStatus.pending,
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        totalAmount: subtotal + deliveryFee,
        deliveryAddress: deliveryAddress.fullAddress,
        deliveryLatitude: deliveryAddress.latitude,
        deliveryLongitude: deliveryAddress.longitude,
        specialInstructions: specialInstructions,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 45)),
      );

      await orderRef.set(order.toFirestore());
      _orders.insert(0, order);
      notifyListeners();
      return order.id;
    } catch (e) {
      _setError('Failed to create order. Please try again.');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUserOrders(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      final querySnapshot = await FirebaseService.ordersCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      _orders = querySnapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _setError('Failed to load orders.');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadAvailableOrders() async {
    _setLoading(true);
    _clearError();

    try {
      final querySnapshot = await FirebaseService.ordersCollection
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: false)
          .get();

      _courierOrders = querySnapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _setError('Failed to load available orders.');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadCourierOrders(String courierId) async {
    _setLoading(true);
    _clearError();

    try {
      final querySnapshot = await FirebaseService.ordersCollection
          .where('courierId', isEqualTo: courierId)
          .orderBy('createdAt', descending: true)
          .get();

      _courierOrders = querySnapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _setError('Failed to load courier orders.');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<bool> acceptOrder(String orderId, String courierId) async {
    _setLoading(true);
    _clearError();

    try {
      await FirebaseService.ordersCollection.doc(orderId).update({
        'courierId': courierId,
        'status': OrderStatus.accepted.toString().split('.').last,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Update local state
      final orderIndex = _courierOrders.indexWhere((order) => order.id == orderId);
      if (orderIndex != -1) {
        _courierOrders.removeAt(orderIndex);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to accept order.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateOrderStatus(String orderId, OrderStatus status) async {
    _setLoading(true);
    _clearError();

    try {
      await FirebaseService.ordersCollection.doc(orderId).update({
        'status': status.toString().split('.').last,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Update local state
      _updateLocalOrderStatus(orderId, status);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update order status.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _updateLocalOrderStatus(String orderId, OrderStatus status) {
    // Update in user orders
    final userOrderIndex = _orders.indexWhere((order) => order.id == orderId);
    if (userOrderIndex != -1) {
      final updatedOrder = OrderModel(
        id: _orders[userOrderIndex].id,
        userId: _orders[userOrderIndex].userId,
        storeId: _orders[userOrderIndex].storeId,
        courierId: _orders[userOrderIndex].courierId,
        status: status,
        items: _orders[userOrderIndex].items,
        subtotal: _orders[userOrderIndex].subtotal,
        deliveryFee: _orders[userOrderIndex].deliveryFee,
        totalAmount: _orders[userOrderIndex].totalAmount,
        deliveryAddress: _orders[userOrderIndex].deliveryAddress,
        deliveryLatitude: _orders[userOrderIndex].deliveryLatitude,
        deliveryLongitude: _orders[userOrderIndex].deliveryLongitude,
        specialInstructions: _orders[userOrderIndex].specialInstructions,
        createdAt: _orders[userOrderIndex].createdAt,
        updatedAt: DateTime.now(),
        estimatedDeliveryTime: _orders[userOrderIndex].estimatedDeliveryTime,
      );
      _orders[userOrderIndex] = updatedOrder;
    }

    // Update in courier orders
    final courierOrderIndex = _courierOrders.indexWhere((order) => order.id == orderId);
    if (courierOrderIndex != -1) {
      final updatedOrder = OrderModel(
        id: _courierOrders[courierOrderIndex].id,
        userId: _courierOrders[courierOrderIndex].userId,
        storeId: _courierOrders[courierOrderIndex].storeId,
        courierId: _courierOrders[courierOrderIndex].courierId,
        status: status,
        items: _courierOrders[courierOrderIndex].items,
        subtotal: _courierOrders[courierOrderIndex].subtotal,
        deliveryFee: _courierOrders[courierOrderIndex].deliveryFee,
        totalAmount: _courierOrders[courierOrderIndex].totalAmount,
        deliveryAddress: _courierOrders[courierOrderIndex].deliveryAddress,
        deliveryLatitude: _courierOrders[courierOrderIndex].deliveryLatitude,
        deliveryLongitude: _courierOrders[courierOrderIndex].deliveryLongitude,
        specialInstructions: _courierOrders[courierOrderIndex].specialInstructions,
        createdAt: _courierOrders[courierOrderIndex].createdAt,
        updatedAt: DateTime.now(),
        estimatedDeliveryTime: _courierOrders[courierOrderIndex].estimatedDeliveryTime,
      );
      _courierOrders[courierOrderIndex] = updatedOrder;
    }
  }

  Stream<OrderModel?> getOrderStream(String orderId) {
    return FirebaseService.ordersCollection
        .doc(orderId)
        .snapshots()
        .map((doc) => doc.exists ? OrderModel.fromFirestore(doc) : null);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
