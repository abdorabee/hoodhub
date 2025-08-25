# HoodHub - Local Delivery Service App

A comprehensive Flutter-based mobile application connecting customers, stores, and couriers for local delivery services.

## 🚀 Features

### Customer App
- **Authentication**: Sign up, login, password reset
- **Onboarding**: Welcome screens explaining the service
- **Store Browsing**: Browse local stores by category
- **Search & Filter**: Find stores by name, category, or location
- **Product Catalog**: View products with images, prices, and descriptions
- **Shopping Cart**: Add/remove items, manage quantities
- **Checkout**: Select delivery address, add special instructions
- **Order Tracking**: Real-time order status updates
- **Profile Management**: Manage addresses, view order history

### Courier App
- **Order Management**: View available orders and accept deliveries
- **Delivery Tracking**: Update order status throughout delivery process
- **Navigation**: Integrated maps for delivery routes
- **Earnings Dashboard**: Track daily, weekly, and total earnings
- **Order History**: View completed deliveries

### Core Features
- **Real-time Updates**: Live order status synchronization
- **Push Notifications**: Order updates and new delivery alerts
- **Material 3 Design**: Modern, accessible UI following Google's design system
- **Offline Support**: Basic functionality when connectivity is limited

## 🛠 Tech Stack

- **Framework**: Flutter 3.10+
- **Language**: Dart
- **Backend**: Firebase (Firestore, Auth, FCM, Storage)
- **State Management**: Provider
- **Navigation**: GoRouter
- **Maps**: Google Maps Flutter
- **Notifications**: Firebase Cloud Messaging + Local Notifications
- **UI**: Material 3 Design System

## 🎨 Design System

- **Primary Color**: #4CAF50 (Green - trust, freshness)
- **Secondary Color**: #FFC107 (Yellow - highlights, attention)
- **Typography**: Inter font family
- **Layout**: 8pt grid system
- **Components**: Material 3 components with custom styling

## 📱 Screenshots

*Screenshots will be added after UI implementation*

## 🏗 Project Structure

```
lib/
├── core/
│   ├── models/          # Data models
│   ├── providers/       # State management
│   ├── services/        # Business logic services
│   ├── theme/          # App theming
│   └── router/         # Navigation configuration
├── features/
│   ├── auth/           # Authentication screens
│   ├── onboarding/     # Welcome screens
│   ├── customer/       # Customer app features
│   └── courier/        # Courier app features
└── main.dart           # App entry point
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.10 or higher
- Dart SDK 3.0 or higher
- Firebase project setup
- Google Maps API key
- Android Studio / VS Code

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/hoodhub.git
   cd hoodhub
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project
   - Enable Authentication, Firestore, and Cloud Messaging
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the appropriate directories
   - Update `firebase_options.dart` with your project configuration

4. **Google Maps Setup**
   - Get a Google Maps API key
   - Add it to `android/app/src/main/AndroidManifest.xml`:
     ```xml
     <meta-data
         android:name="com.google.android.geo.API_KEY"
         android:value="YOUR_API_KEY_HERE" />
     ```
   - Add it to `ios/Runner/AppDelegate.swift`:
     ```swift
     GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
     ```

5. **Run the app**
   ```bash
   flutter run
   ```

### Loading Mock Data

To populate the app with sample data for testing:

```dart
import 'package:hoodhub/core/services/mock_data_service.dart';

// Call this once to load mock stores, products, and orders
await MockDataService.initializeAllMockData();
```

## 📋 Database Schema

### Users Collection
```javascript
{
  id: string,
  name: string,
  email: string,
  phone: string,
  role: 'customer' | 'courier' | 'admin',
  addresses: Address[],
  profileImageUrl?: string,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

### Stores Collection
```javascript
{
  id: string,
  name: string,
  description: string,
  category: 'restaurant' | 'cafe' | 'grocery' | 'pharmacy' | 'electronics' | 'clothing' | 'other',
  address: string,
  latitude: number,
  longitude: number,
  logoUrl: string,
  coverImageUrl: string,
  rating: number,
  reviewCount: number,
  isOpen: boolean,
  phone: string,
  openingHours: string[],
  deliveryFee: number,
  estimatedDeliveryTime: number,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

### Products Collection
```javascript
{
  id: string,
  storeId: string,
  name: string,
  description: string,
  price: number,
  imageUrl: string,
  isAvailable: boolean,
  category: string,
  tags: string[],
  stockQuantity: number,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

### Orders Collection
```javascript
{
  id: string,
  userId: string,
  storeId: string,
  courierId?: string,
  status: 'pending' | 'accepted' | 'preparing' | 'pickedUp' | 'onTheWay' | 'delivered' | 'cancelled',
  items: OrderItem[],
  subtotal: number,
  deliveryFee: number,
  totalAmount: number,
  deliveryAddress: string,
  deliveryLatitude: number,
  deliveryLongitude: number,
  specialInstructions?: string,
  createdAt: timestamp,
  updatedAt: timestamp,
  estimatedDeliveryTime?: timestamp
}
```

## 🔐 Authentication

The app supports:
- Email/password authentication
- User role-based access (customer/courier)
- Password reset functionality
- Automatic role-based navigation

### Test Accounts

**Customer Account:**
- Email: `customer@hoodhub.com`
- Password: `password123`

**Courier Account:**
- Email: `courier@hoodhub.com`
- Password: `password123`

## 🗺 Maps Integration

- Google Maps for store locations
- Turn-by-turn navigation for couriers
- Real-time location tracking during delivery
- Geocoding for address validation

## 🔔 Push Notifications

- Order status updates for customers
- New order alerts for couriers
- Promotional notifications
- Local notifications for offline scenarios

## 🧪 Testing

Run tests with:
```bash
flutter test
```

For integration tests:
```bash
flutter test integration_test/
```

## 📦 Build & Deployment

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 🚧 Roadmap

### Phase 1 (Current MVP)
- [x] User authentication
- [x] Store browsing and product catalog
- [x] Shopping cart and checkout
- [x] Order management
- [x] Courier app functionality
- [x] Basic notifications

### Phase 2 (Next Release)
- [ ] Payment integration (Stripe/PayPal)
- [ ] Real-time GPS tracking
- [ ] Rating and review system
- [ ] Advanced search and filters
- [ ] Loyalty program

### Phase 3 (Future)
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Admin web dashboard
- [ ] Analytics and reporting
- [ ] AI-powered recommendations

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For support, email support@hoodhub.com or join our Slack channel.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- Material Design team for design guidelines
- Open source community for various packages used

---

**HoodHub** - Connecting communities through local delivery 🚚✨
