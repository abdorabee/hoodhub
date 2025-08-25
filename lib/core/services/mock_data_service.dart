import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/store_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';
import 'firebase_service.dart';

class MockDataService {
  static Future<void> loadMockData() async {
    try {
      // Load and create mock stores
      await _loadMockStores();
      
      // Load and create mock products
      await _loadMockProducts();
      
      print('Mock data loaded successfully');
    } catch (e) {
      print('Error loading mock data: $e');
    }
  }

  static Future<void> _loadMockStores() async {
    try {
      final String storesJson = await rootBundle.loadString('assets/mock_data/stores.json');
      final List<dynamic> storesData = json.decode(storesJson);
      
      final batch = FirebaseService.firestore.batch();
      
      for (final storeData in storesData) {
        final store = StoreModel(
          id: storeData['id'],
          name: storeData['name'],
          description: storeData['description'],
          category: StoreCategory.values.firstWhere(
            (e) => e.toString() == 'StoreCategory.${storeData['category']}',
            orElse: () => StoreCategory.other,
          ),
          address: storeData['address'],
          latitude: storeData['latitude'].toDouble(),
          longitude: storeData['longitude'].toDouble(),
          logoUrl: storeData['logoUrl'],
          coverImageUrl: storeData['coverImageUrl'],
          rating: storeData['rating'].toDouble(),
          reviewCount: storeData['reviewCount'],
          isOpen: storeData['isOpen'],
          phone: storeData['phone'],
          openingHours: List<String>.from(storeData['openingHours']),
          deliveryFee: storeData['deliveryFee'].toDouble(),
          estimatedDeliveryTime: storeData['estimatedDeliveryTime'],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        final docRef = FirebaseService.storesCollection.doc(store.id);
        batch.set(docRef, store.toFirestore());
      }
      
      await batch.commit();
      print('Mock stores created successfully');
    } catch (e) {
      print('Error loading mock stores: $e');
    }
  }

  static Future<void> _loadMockProducts() async {
    try {
      final String productsJson = await rootBundle.loadString('assets/mock_data/products.json');
      final List<dynamic> productsData = json.decode(productsJson);
      
      final batch = FirebaseService.firestore.batch();
      
      for (final productData in productsData) {
        final product = ProductModel(
          id: productData['id'],
          storeId: productData['storeId'],
          name: productData['name'],
          description: productData['description'],
          price: productData['price'].toDouble(),
          imageUrl: productData['imageUrl'],
          isAvailable: productData['isAvailable'],
          category: productData['category'],
          tags: List<String>.from(productData['tags']),
          stockQuantity: productData['stockQuantity'],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        final docRef = FirebaseService.productsCollection.doc(product.id);
        batch.set(docRef, product.toFirestore());
      }
      
      await batch.commit();
      print('Mock products created successfully');
    } catch (e) {
      print('Error loading mock products: $e');
    }
  }

  static Future<void> createMockUsers() async {
    try {
      // Create a mock customer
      final customer = UserModel(
        id: 'mock_customer_1',
        name: 'John Doe',
        email: 'customer@hoodhub.com',
        phone: '+1-555-0100',
        role: UserRole.customer,
        addresses: [
          Address(
            id: 'addr_1',
            label: 'Home',
            street: '123 Customer St',
            city: 'New York',
            state: 'NY',
            zipCode: '10001',
            latitude: 40.7128,
            longitude: -74.0060,
            isDefault: true,
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create a mock courier
      final courier = UserModel(
        id: 'mock_courier_1',
        name: 'Jane Smith',
        email: 'courier@hoodhub.com',
        phone: '+1-555-0200',
        role: UserRole.courier,
        addresses: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final batch = FirebaseService.firestore.batch();
      
      batch.set(
        FirebaseService.usersCollection.doc(customer.id),
        customer.toFirestore(),
      );
      
      batch.set(
        FirebaseService.usersCollection.doc(courier.id),
        courier.toFirestore(),
      );
      
      await batch.commit();
      print('Mock users created successfully');
    } catch (e) {
      print('Error creating mock users: $e');
    }
  }

  static Future<void> createMockOrders() async {
    try {
      final orders = [
        OrderModel(
          id: 'order_1',
          userId: 'mock_customer_1',
          storeId: 'store_1',
          courierId: 'mock_courier_1',
          status: OrderStatus.delivered,
          items: [
            OrderItem(
              productId: 'product_1',
              productName: 'Margherita Pizza',
              productImageUrl: 'https://via.placeholder.com/300x200/4CAF50/FFFFFF?text=Margherita',
              price: 14.99,
              quantity: 1,
            ),
            OrderItem(
              productId: 'product_3',
              productName: 'Caesar Salad',
              productImageUrl: 'https://via.placeholder.com/300x200/4CAF50/FFFFFF?text=Caesar',
              price: 9.99,
              quantity: 1,
            ),
          ],
          subtotal: 24.98,
          deliveryFee: 2.99,
          totalAmount: 27.97,
          deliveryAddress: '123 Customer St, New York, NY 10001',
          deliveryLatitude: 40.7128,
          deliveryLongitude: -74.0060,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
          estimatedDeliveryTime: DateTime.now().subtract(const Duration(minutes: 30)),
        ),
        OrderModel(
          id: 'order_2',
          userId: 'mock_customer_1',
          storeId: 'store_2',
          status: OrderStatus.pending,
          items: [
            OrderItem(
              productId: 'product_4',
              productName: 'Green Smoothie',
              productImageUrl: 'https://via.placeholder.com/300x200/4CAF50/FFFFFF?text=Smoothie',
              price: 7.99,
              quantity: 2,
            ),
          ],
          subtotal: 15.98,
          deliveryFee: 0.0,
          totalAmount: 15.98,
          deliveryAddress: '123 Customer St, New York, NY 10001',
          deliveryLatitude: 40.7128,
          deliveryLongitude: -74.0060,
          createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
          updatedAt: DateTime.now().subtract(const Duration(minutes: 15)),
          estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 20)),
        ),
      ];

      final batch = FirebaseService.firestore.batch();
      
      for (final order in orders) {
        batch.set(
          FirebaseService.ordersCollection.doc(order.id),
          order.toFirestore(),
        );
      }
      
      await batch.commit();
      print('Mock orders created successfully');
    } catch (e) {
      print('Error creating mock orders: $e');
    }
  }

  static Future<void> initializeAllMockData() async {
    await loadMockData();
    await createMockUsers();
    await createMockOrders();
  }
}
