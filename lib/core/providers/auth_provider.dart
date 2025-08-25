import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../services/demo_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _firebaseUser;
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  static const bool _isDemoMode = true; // Set to false for Firebase

  // Getters
  User? get firebaseUser => _firebaseUser;
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isDemoMode ? _user != null : _firebaseUser != null;

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    if (_isDemoMode) {
      DemoAuthService.initializeDemoUsers();
      DemoAuthService.authStateChanges.listen((UserModel? user) {
        _user = user;
        notifyListeners();
      });
    } else {
      FirebaseService.auth.authStateChanges().listen((User? user) {
        _firebaseUser = user;
        if (user != null) {
          _loadUserData(user.uid);
        } else {
          _user = null;
        }
        notifyListeners();
      });
    }
  }

  Future<void> _loadUserData(String uid) async {
    try {
      final doc = await FirebaseService.usersCollection.doc(uid).get();
      if (doc.exists) {
        _user = UserModel.fromFirestore(doc);
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
    notifyListeners();
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      if (_isDemoMode) {
        final user = await DemoAuthService.signInWithEmailAndPassword(email, password);
        _user = user;
        return user != null;
      } else {
        final credential = await FirebaseService.auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        
        if (credential.user != null) {
          await _loadUserData(credential.user!.uid);
          return true;
        }
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      String errorCode = e.toString().replaceAll('Exception: ', '');
      _setError(_getAuthErrorMessage(errorCode));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phone,
    UserRole role = UserRole.customer,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      if (_isDemoMode) {
        final user = await DemoAuthService.createUserWithEmailAndPassword(
          email: email,
          password: password,
          name: name,
          phone: phone,
          role: role,
        );
        _user = user;
        return user != null;
      } else {
        final credential = await FirebaseService.auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        if (credential.user != null) {
          final user = UserModel(
            id: credential.user!.uid,
            name: name,
            email: email,
            phone: phone,
            role: role,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await FirebaseService.usersCollection
              .doc(credential.user!.uid)
              .set(user.toFirestore());

          _user = user;
          
          // Subscribe to FCM topic based on role
          final fcmToken = await FirebaseService.getFCMToken();
          if (fcmToken != null) {
            await FirebaseService.subscribeToTopic(role.toString().split('.').last);
          }

          return true;
        }
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      String errorCode = e.toString().replaceAll('Exception: ', '');
      _setError(_getAuthErrorMessage(errorCode));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      if (_isDemoMode) {
        await DemoAuthService.signOut();
      } else {
        await FirebaseService.auth.signOut();
      }
      _user = null;
    } catch (e) {
      _setError('Error signing out. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      if (_isDemoMode) {
        await DemoAuthService.sendPasswordResetEmail(email);
        return true;
      } else {
        await FirebaseService.auth.sendPasswordResetEmail(email: email);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
    List<Address>? addresses,
  }) async {
    if (_user == null) return false;

    _setLoading(true);
    _clearError();

    try {
      final updatedUser = _user!.copyWith(
        name: name,
        phone: phone,
        addresses: addresses,
        updatedAt: DateTime.now(),
      );

      await FirebaseService.usersCollection
          .doc(_user!.id)
          .update(updatedUser.toFirestore());

      _user = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Error updating profile. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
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
    notifyListeners();
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
