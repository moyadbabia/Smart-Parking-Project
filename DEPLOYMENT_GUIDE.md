# Smart Parking App - Deployment Guide

## 📦 Project Backup

**Backup Archive**: [Download Complete Project](https://www.genspark.ai/api/files/s/naOTkn9e)
- **Size**: 776 KB
- **Format**: tar.gz
- **Contents**: Complete Flutter project with all source code, assets, and configuration

---

## 🚀 Quick Start

### Prerequisites
- Flutter 3.35.4 (Dart 3.9.2)
- Android Studio / VS Code
- Git

### Installation Steps

1. **Download and Extract**
   ```bash
   # Download the backup file
   wget https://www.genspark.ai/api/files/s/naOTkn9e -O smart_parking.tar.gz
   
   # Extract
   tar -xzf smart_parking.tar.gz
   cd flutter_app
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   flutter gen-l10n
   ```

3. **Run the App**
   ```bash
   # Web preview
   flutter run -d chrome
   
   # Android emulator
   flutter run -d android
   
   # Release build
   flutter build web --release
   flutter build apk --release
   ```

---

## 🌍 Localization Features

### Supported Languages
- **Arabic (العربية)** - Default for KSA market
- **English** - Secondary language

### Language Switching
Users can switch languages via: **Profile → Language → Select Arabic/English**

### RTL Support
- Full right-to-left layout for Arabic
- Automatic text direction based on selected language
- Arabic numerals in Arabic locale
- SAR currency formatting with proper Arabic positioning

### Localization Files
```
lib/l10n/
  ├── app_ar.arb       # Arabic translations (70+ strings)
  ├── app_en.arb       # English translations (70+ strings)
  └── app_localizations.dart  # Generated localization class
```

---

## 💰 Currency & Pricing

### SAR (Saudi Riyal) Integration
- All prices displayed in SAR (ر.س)
- Example: ر.س 15.00/ساعة
- USD to SAR conversion utility: `lib/core/utils/currency_utils.dart`
- Default conversion rate: 1 USD = 3.75 SAR

### Price Display Format
- Arabic: **ر.س 15.00/ساعة**
- English: **SAR 15.00/hour**

### Sample Pricing
```dart
// Downtown Plaza: SAR 18.75/hour (USD 5.00)
// Airport Terminal: SAR 30.00/hour (USD 8.00)
// Shopping Mall: SAR 11.25/hour (USD 3.00)
```

---

## 🏗️ Project Structure

```
flutter_app/
├── lib/
│   ├── core/
│   │   ├── theme/
│   │   │   └── app_theme.dart           # Material Design 3 theme
│   │   └── utils/
│   │       └── currency_utils.dart      # Currency conversion
│   ├── models/
│   │   ├── parking_lot.dart             # Parking lot data model
│   │   ├── parking_spot.dart            # Spot data model
│   │   └── parking_session.dart         # Session data model
│   ├── services/
│   │   ├── data_service.dart            # Demo data provider (Hive)
│   │   └── language_provider.dart       # Language state management
│   ├── screens/
│   │   ├── home_screen.dart             # Main dashboard
│   │   ├── parking_map_screen.dart      # Interactive map
│   │   ├── booking_screen.dart          # Spot booking
│   │   ├── active_session_screen.dart   # Live session tracker
│   │   ├── history_screen.dart          # Booking history
│   │   └── profile_screen.dart          # User profile & settings
│   ├── l10n/
│   │   ├── app_ar.arb                   # Arabic translations
│   │   ├── app_en.arb                   # English translations
│   │   └── app_localizations.dart       # Generated
│   └── main.dart                        # App entry point
├── assets/
│   ├── images/                          # App images
│   └── icons/
│       └── app_icon.png                 # App launcher icon
├── android/                             # Android configuration
├── web/                                 # Web configuration
├── pubspec.yaml                         # Dependencies
├── l10n.yaml                            # Localization config
└── README.md                            # Project documentation
```

---

## 🎨 Design System

### Color Palette
- **Primary**: Blue (#1976D2)
- **Accent**: Light Blue (#64B5F6)
- **Success**: Green (#4CAF50)
- **Warning**: Orange (#FF9800)
- **Error**: Red (#F44336)
- **Background**: White (#FFFFFF)
- **Surface**: Light Gray (#F5F5F5)

### Typography
- **Font Family**: Roboto (Default Material)
- **Arabic Support**: System fonts with proper Arabic rendering
- **Sizes**: 
  - Headline: 24sp
  - Title: 20sp
  - Body: 16sp
  - Caption: 14sp

### UI Components
- Material Design 3 components
- Elevated cards with shadows
- Rounded corners (12px radius)
- Bottom navigation bar
- Floating action buttons
- Status chips with color coding

---

## 🔥 Firebase Integration (Production)

### Setup Requirements

1. **Create Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create new project: "Smart Parking KSA"
   - Enable Google Analytics (optional)

2. **Add Android App**
   ```
   Package name: com.smartparking.park
   SHA-1: (Generate using: cd android && ./gradlew signingReport)
   ```

3. **Download Configuration**
   - Download `google-services.json`
   - Place in: `android/app/google-services.json`

4. **Enable Services**
   - Firestore Database (for real-time data)
   - Firebase Authentication (for user accounts)
   - Firebase Storage (for user photos/documents)
   - Cloud Functions (for business logic)

5. **Update Dependencies**
   ```yaml
   # pubspec.yaml
   dependencies:
     firebase_core: 3.6.0
     cloud_firestore: 5.4.3
     firebase_auth: 5.3.3
     firebase_storage: 12.3.2
   ```

6. **Initialize Firebase**
   ```dart
   // lib/main.dart
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```

### Database Schema (Firestore)

```
collections/
├── parking_lots/
│   └── {lot_id}
│       ├── name: string
│       ├── address: string
│       ├── latitude: number
│       ├── longitude: number
│       ├── total_spots: number
│       ├── available_spots: number
│       └── price_per_hour: number (in SAR)
│
├── parking_spots/
│   └── {spot_id}
│       ├── lot_id: string (reference)
│       ├── number: string
│       ├── row: string
│       ├── status: string (available|occupied|reserved|disabled)
│       ├── last_updated: timestamp
│       └── floor: number
│
├── parking_sessions/
│   └── {session_id}
│       ├── user_id: string (reference)
│       ├── spot_id: string (reference)
│       ├── lot_id: string (reference)
│       ├── start_time: timestamp
│       ├── end_time: timestamp
│       ├── duration: number (minutes)
│       ├── cost: number (SAR)
│       ├── status: string (active|completed|cancelled)
│       └── payment_status: string
│
├── users/
│   └── {user_id}
│       ├── name: string
│       ├── email: string
│       ├── phone: string
│       ├── language: string (ar|en)
│       ├── total_sessions: number
│       ├── total_spent: number (SAR)
│       └── created_at: timestamp
│
└── payments/
    └── {payment_id}
        ├── session_id: string (reference)
        ├── user_id: string (reference)
        ├── amount: number (SAR)
        ├── method: string (apple_pay|card)
        ├── status: string (pending|completed|failed)
        ├── transaction_id: string
        └── created_at: timestamp
```

---

## 💳 Payment Integration

### Supported Methods
- Apple Pay (iOS)
- Google Pay (Android)
- Credit/Debit Cards (Visa, Mastercard, Mada)

### Integration Options

#### Option 1: Stripe (Recommended)
```dart
dependencies:
  flutter_stripe: ^10.0.0

// Initialize
Stripe.publishableKey = 'pk_live_...';
```

#### Option 2: HyperPay (Middle East Focus)
- Supports Mada, Sadad, and local payment methods
- Saudi Arabia certified
- PCI-DSS compliant

#### Option 3: Tap Payments
- MENA region specialist
- Supports Arabic interface
- Multiple local payment methods

### Payment Flow
1. User selects parking duration
2. App calculates cost in SAR
3. User chooses payment method
4. Payment is authorized
5. Session starts immediately
6. Payment is captured when session ends

---

## 🚗 AI Camera Integration (Optional)

### Milestone XProtect Integration

The app is designed to integrate with Milestone XProtect VMS for real-time parking spot detection using AI.

#### Architecture
```
Cameras → Milestone XProtect → AI Vision Service → Backend → Mobile App
```

#### AI Service Setup
1. Deploy Python AI service (YOLO/OpenCV)
2. Connect to Milestone via MIP SDK
3. Process camera feeds for vehicle detection
4. Update spot status in Firestore
5. Push real-time updates to mobile app

#### Data Flow
```json
{
  "camera_id": "CAM_01",
  "spot_id": "A12",
  "status": "OCCUPIED",
  "confidence": 0.92,
  "timestamp": "2026-02-06T10:15:00Z"
}
```

---

## 📱 Building for Production

### Android APK (Release)

```bash
# Clean build
flutter clean
flutter pub get

# Generate signing key (first time only)
keytool -genkey -v -keystore ~/smart-parking-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias smart-parking

# Create key.properties
cat > android/key.properties << EOF
storePassword=<your-password>
keyPassword=<your-password>
keyAlias=smart-parking
storeFile=<path-to-your-key>
EOF

# Build release APK
flutter build apk --release --target-platform android-arm64

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

**Output**: `build/app/outputs/flutter-apk/app-release.apk`

### Web (Release)

```bash
# Build for web
flutter build web --release

# Deploy to hosting
# Firebase Hosting
firebase deploy --only hosting

# Or any static hosting (Netlify, Vercel, etc.)
```

---

## 🌐 Deployment Checklist

### Pre-Launch
- [ ] Update app icon and splash screen
- [ ] Configure Firebase project
- [ ] Set up payment provider
- [ ] Test Arabic and English languages
- [ ] Verify SAR currency display
- [ ] Test on physical Android devices
- [ ] Performance testing
- [ ] Security audit
- [ ] Privacy policy and terms of service
- [ ] Google Play Store assets (screenshots, description)

### Google Play Store
- [ ] Create developer account
- [ ] Prepare app listing (Arabic & English)
- [ ] Upload screenshots (Arabic & English)
- [ ] Set pricing (Free with in-app purchases)
- [ ] Submit for review

### Apple App Store (Future)
- [ ] Enroll in Apple Developer Program
- [ ] Configure iOS project
- [ ] Test on iOS devices
- [ ] Submit for review

---

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Manual Testing Checklist
- [ ] Language switching (Arabic ↔ English)
- [ ] Currency display (SAR formatting)
- [ ] RTL layout (Arabic mode)
- [ ] Navigation between screens
- [ ] Parking spot booking flow
- [ ] Session timer countdown
- [ ] History display
- [ ] Profile updates
- [ ] Payment flow simulation

---

## 📊 Analytics & Monitoring

### Recommended Tools
1. **Firebase Analytics** - User behavior tracking
2. **Firebase Crashlytics** - Crash reporting
3. **Firebase Performance** - App performance monitoring
4. **Google Analytics** - Web version analytics

### Key Metrics to Track
- Daily active users (DAU)
- Session duration
- Booking completion rate
- Payment success rate
- Language preference distribution
- Average booking value (SAR)
- User retention rate

---

## 🔒 Security Best Practices

1. **API Keys**
   - Never commit API keys to Git
   - Use environment variables
   - Rotate keys regularly

2. **User Data**
   - Encrypt sensitive data
   - GDPR/PDPL compliance
   - Secure data transmission (HTTPS/TLS)

3. **Payment Security**
   - PCI-DSS compliance
   - Tokenization for card data
   - 3D Secure authentication

4. **Firebase Security Rules**
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
       match /parking_sessions/{sessionId} {
         allow read: if request.auth != null;
         allow write: if request.auth != null && request.auth.uid == resource.data.user_id;
       }
     }
   }
   ```

---

## 🆘 Support & Troubleshooting

### Common Issues

**Issue**: App shows blank screen on startup
```bash
Solution: Clear cache and rebuild
flutter clean
flutter pub get
flutter run
```

**Issue**: Localization not working
```bash
Solution: Regenerate localization files
flutter gen-l10n
flutter run
```

**Issue**: Build fails on Android
```bash
Solution: Sync Gradle files
cd android
./gradlew clean
cd ..
flutter build apk --release
```

### Getting Help
- Check [Flutter Documentation](https://flutter.dev/docs)
- Review [Firebase Documentation](https://firebase.google.com/docs)
- Search [Stack Overflow](https://stackoverflow.com/questions/tagged/flutter)

---

## 📄 License

This project is proprietary software for Smart Parking KSA.

---

## 👥 Credits

**Developed by**: Smart Parking Development Team  
**Version**: 1.0.0  
**Release Date**: February 2026  
**Target Market**: Saudi Arabia (Global expansion planned)

---

## 📮 Contact

For technical support or business inquiries:
- **Email**: support@smartparking.sa
- **Website**: https://smartparking.sa
- **Phone**: +966 XX XXX XXXX

---

**🚀 Ready to revolutionize parking management in Saudi Arabia!**
