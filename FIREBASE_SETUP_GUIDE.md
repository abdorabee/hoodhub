# 🔥 Firebase Setup Guide for HoodHub

## Step-by-Step Firebase Configuration

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Create a project"**
3. Project name: `hoodhub-delivery`
4. Disable Google Analytics (optional)
5. Click **"Create project"**

### 2. Enable Authentication
1. In Firebase Console → **"Authentication"**
2. Click **"Get started"**
3. **"Sign-in method"** tab
4. Enable **"Email/Password"** provider
5. Click **"Save"**

### 3. Set up Firestore Database
1. Go to **"Firestore Database"**
2. Click **"Create database"**
3. Choose **"Start in test mode"**
4. Select your region
5. Click **"Done"**

### 4. Add Web App
1. Project Overview → Click web icon `</>`
2. App nickname: `hoodhub-web`
3. Check **"Firebase Hosting"** (optional)
4. Click **"Register app"**
5. **COPY THE CONFIG** (you'll need this!)

### 5. Update Your App

Once you have the Firebase config, follow these steps:

#### A. Update firebase_options.dart
Replace the placeholder values in `lib/firebase_options.dart` with your real config:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_ACTUAL_API_KEY',
  appId: 'YOUR_ACTUAL_APP_ID',
  messagingSenderId: 'YOUR_SENDER_ID',
  projectId: 'your-project-id',
  authDomain: 'your-project-id.firebaseapp.com',
  storageBucket: 'your-project-id.appspot.com',
);
```

#### B. Switch to Firebase Mode
In `lib/core/providers/auth_provider.dart`, change:
```dart
static const bool _isDemoMode = false; // Change from true to false
```

#### C. Set Firestore Security Rules
In Firebase Console → Firestore → Rules, replace with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Everyone can read stores and products
    match /stores/{document=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    match /products/{document=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // Orders - users can read/write their own orders
    match /orders/{orderId} {
      allow read, write: if request.auth != null && 
        (resource.data.userId == request.auth.uid || 
         resource.data.courierId == request.auth.uid);
    }
  }
}
```

### 6. Load Sample Data
After setup, run this in your app to populate with sample data:

```dart
import 'package:hoodhub/core/services/mock_data_service.dart';

// Call once to populate your database
await MockDataService.initializeAllMockData();
```

## 🔧 Quick Commands

After Firebase setup:
```bash
flutter clean
flutter pub get
flutter run -d chrome
```

## 🚨 Common Issues

**Issue**: "Firebase not initialized"
**Fix**: Make sure you call `Firebase.initializeApp()` in main.dart

**Issue**: "Permission denied"
**Fix**: Check Firestore security rules

**Issue**: "Invalid API key"
**Fix**: Double-check your firebase_options.dart values

## 📱 Test Accounts

After setup, you can create accounts through the app or use:
- Any email/password combination for new signups
- The app will automatically create user profiles in Firestore

---

**Ready to switch to Firebase?** Just paste your config and change `_isDemoMode = false`!
