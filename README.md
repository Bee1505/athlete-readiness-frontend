# 🏃 Athletiq — Flutter Frontend

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=flat&logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-lightgrey?style=flat)
![License](https://img.shields.io/badge/License-MIT-green?style=flat)

A cross-platform Flutter application for athlete performance monitoring and readiness tracking. Athletes can log daily wellness check-ins, track training loads, monitor their ACWR injury-risk score, generate PDF reports, and upgrade to premium via **M-Pesa**.

> **Backend API:** [athlete-readiness-backend](https://github.com/Bee1505/athlete-readiness-backend) — Flask REST API

---

## ✨ Features

| Feature | Description |
|---|---|
| 🔐 **Auth** | JWT-secured register & login flow |
| 📋 **Daily Readiness Check-in** | Log sleep quality, fatigue, muscle soreness, mood, and HRV |
| 📈 **ACWR Dashboard** | Visualise Acute:Chronic Workload Ratio with a risk traffic-light indicator |
| 🏋️ **Training Log** | Record and review session history with RPE and duration |
| 📊 **Progress Charts** | Interactive line charts (fl_chart) for readiness trends |
| 📄 **PDF Export** | Generate and share athlete readiness reports |
| 💳 **M-Pesa Premium** | Upgrade to premium via Safaricom Daraja STK Push |
| 🛡️ **Admin Dashboard** | View platform stats, manage users, inspect activity logs |
| ⚙️ **Settings** | Change password, toggle notifications, delete account |

---

## 🏗️ App Architecture

```
lib/
├── main.dart                        # App entry point
├── models/
│   └── user.dart                    # User data model
├── state/
│   └── app_state.dart               # Global singleton state (session, premium flag)
├── services/
│   ├── api_service.dart             # All HTTP calls to backend (ApiService + AdminApiService)
│   ├── recommendation_service.dart  # AI-style readiness recommendations
│   └── pdf_service.dart             # PDF generation & export
├── screens/
│   ├── login_screen.dart
│   ├── dashboard_screen.dart        # Home overview & readiness summary
│   ├── readiness_screen.dart        # Daily check-in form
│   ├── training_log_screen.dart     # Log & view training sessions
│   ├── progress_screen.dart         # Charts & ACWR display
│   ├── premium_screen.dart          # M-Pesa payment flow
│   ├── admin_dashboard_screen.dart  # Admin-only management panel
│   └── settings_screen.dart
└── widgets/
    └── custom_button.dart
```

### State Management
A lightweight singleton (`AppState`) holds the active user session, premium flag, and notification preference — no external state management library required.

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.x
- Android Studio / Xcode (for mobile) or a modern browser (for web)
- The [backend API](https://github.com/Bee1505/athlete-readiness-backend) running locally or on Render

### Setup

```bash
# 1. Clone the repo
git clone https://github.com/Bee1505/athlete-readiness-frontend.git
cd athlete-readiness-frontend

# 2. Install dependencies
flutter pub get

# 3. Configure the backend URL
# Open lib/services/api_service.dart and update:
static const String baseUrl = "http://<your-backend-url>:5000";

# 4. Run the app
flutter run                  # defaults to connected device
flutter run -d chrome        # run in browser
flutter run -d android       # run on Android
```

---

## 📦 Key Dependencies

| Package | Purpose |
|---|---|
| `http` | REST API communication |
| `fl_chart` | Interactive charts for progress & ACWR |
| `pdf` + `printing` | PDF report generation and sharing |
| `path_provider` | File system access for PDF export |

---

## 🤝 Related

- **Backend API:** [athlete-readiness-backend](https://github.com/Bee1505/athlete-readiness-backend)
