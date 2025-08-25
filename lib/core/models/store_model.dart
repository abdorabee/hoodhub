import 'package:cloud_firestore/cloud_firestore.dart';

enum StoreCategory {
  restaurant,
  cafe,
  grocery,
  pharmacy,
  electronics,
  clothing,
  other
}

class StoreModel {
  final String id;
  final String name;
  final String description;
  final StoreCategory category;
  final String address;
  final double latitude;
  final double longitude;
  final String logoUrl;
  final String coverImageUrl;
  final double rating;
  final int reviewCount;
  final bool isOpen;
  final String phone;
  final List<String> openingHours;
  final double deliveryFee;
  final int estimatedDeliveryTime; // in minutes
  final DateTime createdAt;
  final DateTime updatedAt;

  StoreModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.logoUrl,
    this.coverImageUrl = '',
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isOpen = true,
    required this.phone,
    this.openingHours = const [],
    this.deliveryFee = 0.0,
    this.estimatedDeliveryTime = 30,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StoreModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StoreModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: StoreCategory.values.firstWhere(
        (e) => e.toString() == 'StoreCategory.${data['category']}',
        orElse: () => StoreCategory.other,
      ),
      address: data['address'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      logoUrl: data['logoUrl'] ?? '',
      coverImageUrl: data['coverImageUrl'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      isOpen: data['isOpen'] ?? true,
      phone: data['phone'] ?? '',
      openingHours: List<String>.from(data['openingHours'] ?? []),
      deliveryFee: (data['deliveryFee'] ?? 0.0).toDouble(),
      estimatedDeliveryTime: data['estimatedDeliveryTime'] ?? 30,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'category': category.toString().split('.').last,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'logoUrl': logoUrl,
      'coverImageUrl': coverImageUrl,
      'rating': rating,
      'reviewCount': reviewCount,
      'isOpen': isOpen,
      'phone': phone,
      'openingHours': openingHours,
      'deliveryFee': deliveryFee,
      'estimatedDeliveryTime': estimatedDeliveryTime,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  String get categoryDisplayName {
    switch (category) {
      case StoreCategory.restaurant:
        return 'Restaurant';
      case StoreCategory.cafe:
        return 'Cafe';
      case StoreCategory.grocery:
        return 'Grocery';
      case StoreCategory.pharmacy:
        return 'Pharmacy';
      case StoreCategory.electronics:
        return 'Electronics';
      case StoreCategory.clothing:
        return 'Clothing';
      case StoreCategory.other:
        return 'Other';
    }
  }

  String get deliveryTimeText {
    return '$estimatedDeliveryTime-${estimatedDeliveryTime + 10} min';
  }
}
