# 📱 دليل تشغيل LIM DZ Guardian على Android

## المتطلبات أولاً

### 1. تثبيت Flutter
```bash
# تحقق إذا Flutter مثبت
flutter --version
# يجب أن يكون >= 3.16.0

# إذا مش مثبت — حمّله من:
# https://docs.flutter.dev/get-started/install/windows/android
```

### 2. تثبيت Android Studio
- حمّله من: https://developer.android.com/studio
- افتح Android Studio → SDK Manager → تأكد من:
  - ✅ Android SDK Platform 34 (Android 14)
  - ✅ Android SDK Build-Tools 34
  - ✅ Android Emulator

### 3. تحقق من كل شيء
```bash
flutter doctor
# يجب أن كل الـ checks تكون ✅ خضراء
```

---

## خطوات التشغيل

### الخطوة 1 — افتح المشروع
```bash
# فك الضغط على limdz_guardian_flutter.zip
# ثم:
cd limdz_guardian
```

### الخطوة 2 — أضف dependency ناقصة
في `pubspec.yaml` أضف `provider` في dependencies:
```yaml
dependencies:
  provider: ^6.1.2    # ← أضف هذا السطر
  flutter_riverpod: ^2.4.9
  # ... باقي الـ packages
```

### الخطوة 3 — ثبّت الـ packages
```bash
flutter pub get
```

### الخطوة 4 — شغّل على المحاكي (Emulator)

**إنشاء محاكي:**
```
Android Studio → Device Manager → Create Device
→ Pixel 8 Pro → API 34 → Finish
```

**تشغيل المحاكي:**
```bash
flutter emulators --launch <emulator_id>
# أو من Android Studio مباشرة
```

**شغّل التطبيق:**
```bash
flutter run
```

---

## تشغيل على هاتف حقيقي (أسرع)

### 1. فعّل Developer Options
```
الإعدادات → حول الهاتف → رقم الإصدار
اضغط 7 مرات → Developer Options مفعّل
```

### 2. فعّل USB Debugging
```
الإعدادات → Developer Options → USB Debugging ✅
```

### 3. وصّل الهاتف بـ USB
```bash
# تحقق أن الهاتف ظهر
adb devices
# يجب تظهر: List of devices attached → XXXXXXX device
```

### 4. شغّل
```bash
flutter run
# إذا عندك أكثر من جهاز:
flutter run -d <device_id>
```

---

## حل مشاكل شائعة

### ❌ Gradle build failed
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### ❌ SDK not found
```bash
# في Android Studio: File → Project Structure → SDK Location
# انسخ المسار وأضفه في:
# C:\Users\<user>\AppData\Local\Android\sdk  (Windows)
# ~/Library/Android/sdk                       (Mac)
```

### ❌ Package not found (provider)
```bash
# تأكد أضفت provider في pubspec.yaml
flutter pub add provider
flutter pub get
```

### ❌ Minimum SDK error
في `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        minSdkVersion 21    // ← تأكد هذا
        targetSdkVersion 34
    }
}
```

### ❌ Multidex error
في `android/app/build.gradle`:
```gradle
defaultConfig {
    multiDexEnabled true  // ← أضف هذا
}
dependencies {
    implementation 'androidx.multidex:multidex:2.0.1'
}
```

---

## pubspec.yaml الكامل (النسخة المبسطة للتشغيل السريع)

إذا واجهت مشاكل مع packages كثيرة، استخدم هذه النسخة المبسطة أولاً:

```yaml
name: limdz_guardian
description: LIM DZ Guardian - Personal Safety Platform
version: 1.0.0+1
publish_to: none

environment:
  sdk: ">=3.2.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # State
  provider: ^6.1.2

  # UI
  flutter_animate: ^4.5.0
  google_fonts: ^6.2.1

  # Storage
  shared_preferences: ^2.2.2

  # Permissions
  permission_handler: ^11.3.0
  geolocator: ^11.0.0

  # Utils
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1

flutter:
  uses-material-design: true
  generate: true
```

---

## android/app/build.gradle الكامل

```gradle
android {
    namespace "dz.limdz.guardian"
    compileSdkVersion 34

    defaultConfig {
        applicationId "dz.limdz.guardian"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
        multiDexEnabled true
    }

    buildTypes {
        release {
            signingConfig signingConfigs.debug
            minifyEnabled false
        }
    }
}

dependencies {
    implementation 'androidx.multidex:multidex:2.0.1'
}
```

---

## android/AndroidManifest.xml — Permissions

أضف هذه الصلاحيات داخل `<manifest>`:

```xml
<!-- Location -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />

<!-- Camera & Mic -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />

<!-- SMS (offline SOS fallback) -->
<uses-permission android:name="android.permission.SEND_SMS" />
<uses-permission android:name="android.permission.READ_CONTACTS" />

<!-- Network -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

<!-- Vibration -->
<uses-permission android:name="android.permission.VIBRATE" />

<!-- Wake Lock (SOS background) -->
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
```

---

## ترتيب التشغيل المثالي

```
1. flutter clean
2. flutter pub get
3. flutter run --debug
```

التطبيق سيبدأ بـ:
1. 🌑 Splash Screen (2.8 ثانية)
2. 📖 Onboarding (4 شاشات)
3. 📱 Login (رقم الهاتف)
4. 🔢 OTP (6 أرقام)
5. 🛡️ Safety Mode Selection
6. 🏠 Home Dashboard

---

*LIM DZ Guardian — Abdelilah Sidiali & Selmi Mohamed Ali*
