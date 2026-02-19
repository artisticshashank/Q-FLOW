<div align="center">

# 🌊 Q-Flow

### *Skip the Queue. Own Your Time.*

**Q-Flow** is a modern, full-stack queue & appointment management platform built with Flutter. It bridges the gap between service providers and customers — letting users discover organizations, book time slots, and check in seamlessly via QR codes.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Enabled-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.x-00B4D8?style=for-the-badge)](https://riverpod.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-green?style=for-the-badge)](https://flutter.dev)

</div>

---

## ✨ What is Q-Flow?

Q-Flow eliminates the frustration of waiting in lines. Users can browse service-providing organizations, select available time slots, and receive a **QR code ticket** for their booking. Organization admins get a powerful dashboard to manage services, track bookings, and **scan QR codes** for instant customer check-in.

---

## 🎯 Core Features

### 👤 For Users
| Feature | Description |
|---|---|
| 🔍 **Discover Organizations** | Search and filter service providers by category |
| 📅 **Smart Booking Flow** | Multi-step booking: pick a date → choose a time slot → confirm |
| 🎫 **QR Code Tickets** | Receive a unique QR code for every confirmed booking |
| 📊 **Personal Dashboard** | View upcoming bookings, past history, and quick stats |
| 🔄 **Real-time Updates** | Live booking status with pull-to-refresh support |
| 🔐 **Google Sign-In** | One-tap authentication via Google |

### 🏢 For Organization Admins
| Feature | Description |
|---|---|
| 🗂️ **Service Management** | Add, edit, and manage service offerings |
| 📋 **Booking Overview** | Full view of all incoming customer bookings |
| 📷 **QR Scanner** | Scan customer QR codes for instant check-in |
| 📈 **Analytics Dashboard** | Track bookings, revenue, and service performance |
| 🏷️ **Schedule Management** | Define time slots, exceptions, and availability rules |

---

## 🏗️ Architecture & Tech Stack

```
Q-Flow
├── 🎨 UI Layer       → Flutter (Dark theme, Glassmorphic design)
├── 🧠 State          → Flutter Riverpod 2.x
├── 🗺️ Routing        → Routemaster (role-based navigation)
├── 🔥 Backend        → Firebase (Auth, Firestore, Storage)
├── 📦 Models         → Booking, Service, TimeSlot, Organization, User
└── 🔐 Auth           → Firebase Auth + Google Sign-In
```

### 📦 Key Packages

| Package | Purpose |
|---|---|
| `flutter_riverpod` | Reactive state management |
| `firebase_auth` | User & admin authentication |
| `cloud_firestore` | Real-time NoSQL database |
| `firebase_storage` | Media & file uploads |
| `routemaster` | Declarative, role-based routing |
| `google_sign_in` | OAuth 2.0 Google authentication |
| `qr_flutter` | QR code generation for booking tickets |
| `mobile_scanner` | QR code scanning for org admin check-in |
| `file_picker` | Image/file upload support |
| `intl` | Date & time formatting |

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) `>=3.8.1`
- A Firebase project with **Auth**, **Firestore**, and **Storage** enabled
- Google Sign-In configured in Firebase Console

### 1. Clone the repository
```bash
git clone https://github.com/your-username/q_flow.git
cd q_flow
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Firebase Setup
1. Create a project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Email/Password** and **Google** sign-in methods
3. Create a **Cloud Firestore** database
4. Enable **Firebase Storage**
5. Run the FlutterFire CLI to generate `firebase_options.dart`:
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

### 4. Run the app

```bash
# Web (Chrome)
flutter run -d chrome

# Android
flutter run -d android

# iOS
flutter run -d ios
```

---

## 📁 Project Structure

```
lib/
├── main.dart                        # App entry point & root widget
├── router.dart                      # Role-based route definitions
├── firebase_options.dart            # Firebase configuration
├── roleselection_screen.dart        # Initial role picker (User / Org Admin)
│
├── core/
│   ├── common/                      # Shared widgets (Loader, Error)
│   ├── enums/                       # App-wide enums
│   ├── providers/                   # Global providers (role, theme)
│   └── widgets/                     # Reusable UI components
│
├── features/
│   ├── User_auth/                   # User sign-in / sign-up flow
│   ├── Orga_adminAuth/              # Org admin authentication
│   ├── user_dashboard/              # User home, bookings, search, booking flow
│   ├── Orga_admin_dashboard/        # Admin dashboard, QR scanner
│   └── add_services/                # Service creation by org admins
│
├── models/                          # Data models (Booking, Service, TimeSlot…)
└── theme/                           # App theme & color palette
```

---

## 🔄 App Flow

```
App Launch
    │
    ▼
Role Selection ──────────────────────────────────────────┐
    │                                                     │
    ▼ (User)                                    (Org Admin)▼
User Auth                                       Admin Auth
    │                                                     │
    ▼                                                     ▼
User Dashboard                              Admin Dashboard
 ├─ Search Organizations                     ├─ Overview & Stats
 ├─ Browse Services                          ├─ Manage Bookings
 ├─ Book Time Slot                           ├─ Manage Services
 │   └─ Receive QR Ticket                   ├─ QR Scanner (Check-in)
 └─ View My Bookings                         └─ Analytics
```

---

## 🎨 Design System

Q-Flow uses a rich **dark-mode-first** design with:
- 🌑 Deep dark backgrounds for reduced eye strain
- 🔷 **Glassmorphic containers** for layered visual depth
- 🟣 Vibrant accent colors to highlight actions & stats
- 📱 Responsive layout with `maxWidth: 1200` constraint for large screens

---

## 🛠️ Development

```bash
# Hot reload (in running flutter session)
r

# Hot restart
R

# Run tests
flutter test

# Build for web
flutter build web

# Build for Android
flutter build apk --release
```

---

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<div align="center">

**Built with ❤️ using Flutter & Firebase**

*Q-Flow — Because your time is too valuable to spend in a queue.*

</div>
