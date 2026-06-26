# 🚀 دليل نشر LIM DZ Guardian على Google Play Store

## الخطوة 1 — إنشاء حساب Google Play Console

1. اذهب لـ **https://play.google.com/console**
2. ادفع رسم التسجيل: **$25** (مرة واحدة فقط)
3. أكمل بيانات المطور

---

## الخطوة 2 — إنشاء مفتاح التوقيع (Keystore)

```bash
# في مجلد المشروع
keytool -genkey -v \
  -keystore limdz_guardian.keystore \
  -alias limdz_guardian \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000
```

**سيطلب منك:**
```
Enter keystore password: [اختر كلمة مرور قوية]
Re-enter new password: [أعد كتابتها]
What is your first and last name? Abdelilah Sidiali
What is your organizational unit? LIM DZ
What is your organization? LIM DZ Guardian
What is your City or Locality? Algiers
What is your State or Province? Algiers
What is your two-letter country code? DZ
```

⚠️ **احفظ هذا الملف في مكان آمن — لا يمكن استرجاعه!**

---

## الخطوة 3 — ربط Keystore بالمشروع

أنشئ ملف `android/key.properties`:
```properties
storePassword=كلمة_مرور_الـkeystore
keyPassword=كلمة_مرور_الـkey
keyAlias=limdz_guardian
storeFile=../limdz_guardian.keystore
```

---

## الخطوة 4 — تعديل android/app/build.gradle

```gradle
// أضف هذا في أعلى الملف
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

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

    // أضف هذا
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}
```

---

## الخطوة 5 — أضف android/app/proguard-rules.pro

```proguard
# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Supabase
-keep class io.supabase.** { *; }
-dontwarn io.supabase.**

# Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Keep model classes
-keep class dz.limdz.guardian.** { *; }
```

---

## الخطوة 6 — تحديث AndroidManifest.xml الكامل

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="dz.limdz.guardian">

    <!-- Permissions -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.SEND_SMS" />
    <uses-permission android:name="android.permission.READ_CONTACTS" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.USE_BIOMETRIC" />
    <uses-permission android:name="android.permission.USE_FINGERPRINT" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <application
        android:label="LIM DZ Guardian"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:enableOnBackInvokedCallback="true">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">

            <meta-data
                android:name="io.flutter.embedding.android.NormalTheme"
                android:resource="@style/NormalTheme" />

            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>

            <!-- Deep link -->
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="limdz" android:host="guardian" />
            </intent-filter>
        </activity>

        <!-- FCM Service -->
        <service
            android:name="com.google.firebase.messaging.FirebaseMessagingService"
            android:exported="false">
            <intent-filter>
                <action android:name="com.google.firebase.MESSAGING_EVENT" />
            </intent-filter>
        </service>

        <!-- Maps API Key -->
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="${MAPS_API_KEY}" />
    </application>
</manifest>
```

---

## الخطوة 7 — الأيقونة (App Icon)

### الأحجام المطلوبة لـ Android:
```
android/app/src/main/res/
├── mipmap-mdpi/     ic_launcher.png  (48x48)
├── mipmap-hdpi/     ic_launcher.png  (72x72)
├── mipmap-xhdpi/    ic_launcher.png  (96x96)
├── mipmap-xxhdpi/   ic_launcher.png  (144x144)
└── mipmap-xxxhdpi/  ic_launcher.png  (192x192)
```

### بـ flutter_launcher_icons (أسهل):
```yaml
# أضف في pubspec.yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_icons:
  android: true
  ios: false
  image_path: "assets/icons/app_icon.png"  # 1024x1024 PNG
  adaptive_icon_background: "#080F0B"
  adaptive_icon_foreground: "assets/icons/app_icon_fg.png"
  min_sdk_android: 21
```

```bash
dart run flutter_launcher_icons
```

---

## الخطوة 8 — Splash Screen

```yaml
# في pubspec.yaml
dev_dependencies:
  flutter_native_splash: ^2.3.9

flutter_native_splash:
  color: "#080F0B"
  image: assets/images/splash_logo.png
  android_12:
    color: "#080F0B"
    image: assets/images/splash_logo.png
    icon_background_color: "#0D1F17"
  web: false
  ios: false
```

```bash
dart run flutter_native_splash:create
```

---

## الخطوة 9 — بناء App Bundle للنشر

```bash
# نظّف المشروع أولاً
flutter clean
flutter pub get

# بناء App Bundle (مطلوب من Play Store)
flutter build appbundle --release

# الملف الناتج:
# build/app/outputs/bundle/release/app-release.aab
```

---

## الخطوة 10 — رفع على Play Console

1. افتح **play.google.com/console**
2. **Create app** → اختر اسم التطبيق
3. **Production** → **Create new release**
4. ارفع ملف `app-release.aab`
5. أضف **Release notes** بالعربية والفرنسية والإنجليزية

---

## الخطوة 11 — معلومات Store Listing

### العنوان (30 حرف):
```
LIM DZ Guardian - أمانك في جيبك
```

### الوصف القصير (80 حرف):
```
تطبيق الأمان الشخصي الأول في الجزائر — SOS فوري، تتبع العائلة، بطاقة طبية
```

### الوصف الكامل:
```
🛡️ LIM DZ Guardian — أمانك في جيبك

تطبيق الأمان الشخصي المتكامل المصمم خصيصاً للمواطن الجزائري.

✅ زر SOS الفوري
اضغط مطولاً لإرسال موقعك وصورتك وتسجيل صوتي لجهات اتصالك الموثوقة في ثوانٍ — حتى بدون إنترنت عبر SMS.

✅ تتبع العائلة
راقب أماكن أحبائك في الوقت الفعلي مع تنبيهات الوصول والمغادرة.

✅ البطاقة الطبية الذكية
احفظ معلوماتك الطبية وأنشئ رمز QR يمكن لفرق الإسعاف مسحه في الحالات الحرجة.

✅ البلاغات المجتمعية
شارك في تأمين منطقتك ببلاغات فورية عن الحوادث والحرائق والمشاكل الأمنية.

✅ المساعد الذكي للسلامة
احصل على إرشادات الإسعافات الأولية وإجراءات الطوارئ بالعربية في أي وقت.

✅ أوضاع حماية متخصصة
وضع المرأة | وضع الطالب | كبار السن | المسافر

طُور بفخر بالجزائر للجزائريين 🇩🇿
Developed by Abdelilah Sidiali & Selmi Mohamed Ali
```

### الفئة:
```
Tools / Productivity
```

### التصنيف العمري:
```
Everyone (3+) — لا يحتوي محتوى غير مناسب
```

---

## الخطوة 12 — سياسة الخصوصية (مطلوبة)

يجب نشر صفحة Privacy Policy. الحد الأدنى:

```
Privacy Policy — LIM DZ Guardian

آخر تحديث: يونيو 2026

1. البيانات التي نجمعها:
   - الاسم ورقم الهاتف
   - الموقع الجغرافي (عند تفعيل التتبع)
   - المعلومات الطبية (مشفرة بـ AES-256)
   - بيانات الجهاز

2. كيف نستخدمها:
   - إرسال إشعارات الطوارئ
   - تمكين تتبع العائلة
   - تحسين الخدمة

3. لا نبيع بياناتك لأي طرف ثالث.

4. يمكنك حذف حسابك وجميع بياناتك من الإعدادات.

للتواصل: privacy@limdz.dz
```

انشرها على: **GitHub Pages** أو **Supabase Edge Function** أو أي رابط ثابت.

---

## الخطوة 13 — لقطات الشاشة (Screenshots)

Play Store يطلب **على الأقل 2 لقطة** لكل حجم:

| النوع | الحجم |
|---|---|
| Phone | 1080 x 1920 px |
| 7" Tablet | 1200 x 1920 px |
| 10" Tablet | 1600 x 2560 px |

**الشاشات المقترحة لـ LIM DZ Guardian:**
1. شاشة الـ Home مع زر SOS
2. شاشة SOS أثناء التفعيل
3. خريطة تتبع العائلة
4. البطاقة الطبية + QR
5. المساعد الذكي

---

## Checklist النشر ✅

```
□ Keystore مُنشأ ومحفوظ بأمان
□ key.properties مضاف (وغير مرفوع لـ Git!)
□ .gitignore يتضمن key.properties و*.keystore
□ flutter build appbundle --release نجح
□ Privacy Policy منشورة
□ Store Listing مكتمل (عربي + إنجليزي)
□ Screenshots جاهزة
□ Content Rating مكتمل
□ Target Audience محدد
□ App Category صحيحة
□ Contact email مضاف
```

---

## أضف لـ .gitignore

```gitignore
# Keystore — لا ترفعه أبداً!
*.keystore
*.jks
key.properties
android/key.properties

# Build
build/
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
```

---

*LIM DZ Guardian © 2026 — Abdelilah Sidiali & Selmi Mohamed Ali*
*Made with ❤️ in Algeria 🇩🇿*
