import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/store_model.dart';
import '../models/product_model.dart';
import '../services/firebase_service.dart';

class StoreProvider extends ChangeNotifier {
  List<StoreModel> _stores = [];
  List<ProductModel> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  StoreCategory? _selectedCategory;

  List<StoreModel> get stores => _stores;
  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  StoreCategory? get selectedCategory => _selectedCategory;

  List<StoreModel> get filteredStores {
    var filtered = _stores;

    if (_selectedCategory != null) {
      filtered = filtered.where((store) => store.category == _selectedCategory).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((store) =>
          store.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          store.description.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    return filtered;
  }

  Future<void> loadStores() async {
    _setLoading(true);
    _clearError();

    try {
      final querySnapshot = await FirebaseService.storesCollection
          .orderBy('name')
          .get();

      _stores = querySnapshot.docs
          .map((doc) => StoreModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _setError('Failed to load stores.');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadStoreProducts(String storeId) async {
    _setLoading(true);
    _clearError();

    try {
      final querySnapshot = await FirebaseService.productsCollection
          .where('storeId', isEqualTo: storeId)
          .where('isAvailable', isEqualTo: true)
          .orderBy('name')
          .get();

      _products = querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _setError('Failed to load products.');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<StoreModel?> getStore(String storeId) async {
    try {
      final doc = await FirebaseService.storesCollection.doc(storeId).get();
      if (doc.exists) {
        return StoreModel.fromFirestore(doc);
      }
    } catch (e) {
      print('Error getting store: $e');
    }
    return null;
  }

  Future<ProductModel?> getProduct(String productId) async {
    try {
      final doc = await FirebaseService.productsCollection.doc(productId).get();
      if (doc.exists) {
        return ProductModel.fromFirestore(doc);
      }
    } catch (e) {
      print('Error getting product: $e');
    }
    return null;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(StoreCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    notifyListeners();
  }

  List<StoreModel> getStoresByCategory(StoreCategory category) {
    return _stores.where((store) => store.category == category).toList();
  }

  List<StoreModel> searchStores(String query) {
    if (query.isEmpty) return _stores;
    
    return _stores.where((store) =>
        store.name.toLowerCase().contains(query.toLowerCase()) ||
        store.description.toLowerCase().contains(query.toLowerCase()) ||
        store.categoryDisplayName.toLowerCase().contains(query.toLowerCase())).toList();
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
