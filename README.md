# Authentic SpiceMart — Flutter App

Requires Flutter 3.32+ (Dart 3.8+).

## Setup
```bash
flutter create . --project-name authentic_spicemart --org com.authenticspicemart
flutter pub get
dart run flutter_launcher_icons        # app icon from assets/images/logo.png
flutter run
```

## Android: make links work (call / mail / WhatsApp / web)
In `android/app/src/main/AndroidManifest.xml`, inside `<manifest>` (outside `<application>`) add:
```xml
<queries>
  <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
  <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="mailto"/></intent>
  <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="tel"/></intent>
</queries>
```
Also set `android:label="Authentic SpiceMart"` on `<application>`.

## iOS
In `ios/Runner/Info.plist` add:
```xml
<key>LSApplicationQueriesSchemes</key>
<array><string>https</string><string>mailto</string><string>tel</string></array>
```

## Demo
- Account: `demo@spicemart.com` / `123456` (or create your own on Sign Up, or use Guest)
- Coupon: `SPICE10` (10% off). Free delivery above ₹499.
- Login session, cart, wishlist, addresses and orders persist on the device.

## Going to production (what to replace)
| Now (local demo) | Replace with |
|---|---|
| `services/auth_repository.dart` → `LocalAuthRepository` (plain-text, on-device) | Your backend / Firebase Auth. App only uses the `AuthRepository` interface. |
| `data/mock_data.dart` products & categories | API calls (add a `ProductRepository`). |
| Payment method is only recorded | Razorpay / PhonePe SDK in `checkout_screen.dart`. |
| Generated pack images in `assets/images` | Your real product photos (same file names, or change `Product.image`). |
| Support email/phone/website in `misc_screens.dart` | Your real contact details & policy URL. |
| Sample orders for demo account in `app_state.dart` | Remove the demo seeding block. |

## Structure
`lib/` theme · models · data · services · state (Provider) · widgets · screens
