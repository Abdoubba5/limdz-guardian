# 🛡️ LIM DZ Guardian

> **أمانك في جيبك** — Personal Safety. Real Protection.

A production-ready personal safety platform for Algeria, built with Flutter + Supabase.

**Developed by:** Abdelilah Sidiali & Selmi Mohamed Ali

---

## 📁 Project Structure

```
limdz_guardian/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_colors.dart            # Full color system + gradients
│   │   │   ├── app_text_styles.dart       # Typography (Cairo + Inter)
│   │   │   └── app_constants.dart         # Spacing, sizes, keys, config
│   │   ├── theme/
│   │   │   └── app_theme.dart             # Dark/Light MaterialTheme
│   │   └── services/
│   │       └── sos_service.dart           # SOS state machine + sequence
│   ├── domain/
│   │   └── entities/
│   │       ├── user_entity.dart
│   │       ├── sos_event_entity.dart
│   │       ├── emergency_contact_entity.dart
│   │       └── medical_card_entity.dart
│   └── presentation/
│       ├── navigation/
│       │   └── app_router.dart            # GoRouter + ShellRoute
│       ├── screens/
│       │   ├── home/home_screen.dart      # Dashboard + SOS Hero
│       │   └── sos/sos_screen.dart        # Full SOS state machine UI
│       └── widgets/
│           ├── common/glass_card.dart     # Glassmorphism card
│           └── home/home_widgets.dart     # All home screen widgets
├── supabase_schema.sql                    # Full DB schema with RLS
└── pubspec.yaml                           # All dependencies
```

---

## 🎨 Design System

| Token | Value |
|---|---|
| Primary | `#00C16A` |
| Secondary | `#0B1D16` |
| Danger / SOS | `#FF1744` |
| Accent | `#FF2B55` |
| Success | `#00E676` |
| Warning | `#FFB300` |
| Background | `#080F0B` |
| Arabic Font | Cairo (400–800) |
| English Font | Inter (400–700) |

---

## 🚀 Getting Started

### 1. Prerequisites
```bash
flutter --version   # >= 3.16.0
dart --version      # >= 3.2.0
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Configure Firebase
```bash
flutterfire configure
```

### 4. Configure Supabase
In `lib/main.dart`, replace:
```dart
const supabaseUrl    = 'https://YOUR_PROJECT.supabase.co';
const supabaseAnonKey = 'YOUR_ANON_KEY';
```

### 5. Run Database Schema
Paste `supabase_schema.sql` into Supabase Dashboard → SQL Editor → Run

### 6. Run the app
```bash
flutter run
```

---

## 🗄️ Database Architecture (Supabase)

### Tables
| Table | Purpose |
|---|---|
| `profiles` | User accounts + safety mode |
| `medical_cards` | Blood type, allergies, medications, QR |
| `emergency_contacts` | Trusted contacts with priority ranking |
| `sos_events` | Emergency events with GPS + media |
| `family_groups` | Family circles |
| `family_members` | Group membership |
| `live_locations` | Real-time location (upserted per user) |
| `zones` | Safe/danger geofence zones |
| `incident_reports` | Community incident reporting |
| `report_media` | Media attached to incidents |
| `notifications` | In-app notification center |
| `activity_logs` | User action history |
| `audit_logs` | Admin action audit trail |
| `settings` | Per-user preferences |
| `device_tokens` | FCM push tokens |

### Security
- ✅ Row Level Security on all tables
- ✅ JWT auth via Supabase Auth
- ✅ Public QR access for medical card (read-only)
- ✅ Family location sharing via group membership
- ✅ Admin/Operator role policies

### Realtime
Enabled on: `sos_events`, `live_locations`, `notifications`, `incident_reports`

---

## 📱 App Screens

| Screen | Status |
|---|---|
| Splash | 🔲 Pending |
| Onboarding | 🔲 Pending |
| Auth (Login/Register/OTP) | 🔲 Pending |
| **Home Dashboard** | ✅ Complete |
| **SOS System** | ✅ Complete |
| Trusted Contacts | 🔲 Pending |
| Medical Card + QR | 🔲 Pending |
| Family Tracking | 🔲 Pending |
| Incident Reporting | 🔲 Pending |
| AI Safety Assistant | 🔲 Pending |
| Safety Modes | 🔲 Pending |
| History & Export | 🔲 Pending |
| Settings | 🔲 Pending |

---

## 🆘 SOS Flow

```
User holds SOS button (3s)
        ↓
Countdown (5s → cancel window)
        ↓
Capture: GPS + Photo + Audio
        ↓
    Internet?
   ↙         ↘
YES            NO
Supabase +    SMS fallback
FCM notify    to contacts
   ↘         ↙
  SOS Active State
  (resolve button)
```

---

## 🔑 Key Features

- 🆘 **SOS with 3-step capture** — GPS, photo, audio in sequence
- 📵 **Offline SMS fallback** — works without internet
- 🏥 **Medical QR Card** — scannable by emergency responders
- 👨‍👩‍👧 **Family circles** — real-time location + geofencing
- 🚨 **Incident reporting** — community safety network
- 🤖 **AI Safety Assistant** — Arabic-first emergency guidance
- 🔐 **Biometric + PIN** — Face ID, fingerprint, PIN lock
- 🌙 **Dark mode first** — RTL Arabic UI
- 📊 **Safety Score** — personal safety analytics

---

## 📦 Build for Release

```bash
# Android
flutter build appbundle --release

# iOS
flutter build ipa --release
```

---

*LIM DZ Guardian © 2025 — Abdelilah Sidiali & Selmi Mohamed Ali*
