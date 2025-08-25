import 'dart:async';
import '../models/user_model.dart';

class DemoAuthService {
  static final Map<String, Map<String, dynamic>> _demoUsers = {};
  static UserModel? _currentUser;
  static final StreamController<UserModel?> _authStateController = 
      StreamController<UserModel?>.broadcast();

  static Stream<UserModel?> get authStateChanges => _authStateController.stream;
  static UserModel? get currentUser => _currentUser;

  static Future<UserModel?> signInWithEmailAndPassword(
      String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    if (_demoUsers.containsKey(email)) {
      final userData = _demoUsers[email]!;
      if (userData['password'] == password) {
        _currentUser = UserModel.fromMap(userData['user']);
        _authStateController.add(_currentUser);
        return _currentUser;
      } else {
        throw Exception('wrong-password');
      }
    } else {
      throw Exception('user-not-found');
    }
  }

  static Future<UserModel?> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phone,
    UserRole role = UserRole.customer,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    if (_demoUsers.containsKey(email)) {
      throw Exception('email-already-in-use');
    }

    final user = UserModel(
      id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      role: role,
      addresses: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _demoUsers[email] = {
      'password': password,
      'user': user.toMap(),
    };

    _currentUser = user;
    _authStateController.add(_currentUser);
    return _currentUser;
  }

  static Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _currentUser = null;
    _authStateController.add(null);
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // In demo mode, just simulate success
    print('Demo: Password reset email sent to $email');
  }

  static void initializeDemoUsers() {
    // Create demo customer
    _demoUsers['customer@hoodhub.com'] = {
      'password': 'password123',
      'user': UserModel(
        id: 'demo_customer_1',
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
      ).toMap(),
    };

    // Create demo courier
    _demoUsers['courier@hoodhub.com'] = {
      'password': 'password123',
      'user': UserModel(
        id: 'demo_courier_1',
        name: 'Jane Smith',
        email: 'courier@hoodhub.com',
        phone: '+1-555-0200',
        role: UserRole.courier,
        addresses: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ).toMap(),
    };
  }
}
