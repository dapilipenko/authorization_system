# Authorization System

A complete Flutter authorization system with a modern **Mint–Teal–Blue–Navy** color palette, featuring secure login, registration, profile management, and biometric authentication.

---

## 🎨 Color Palette

| Role | Name  | HEX       | RGB                 |
|------|-------|-----------|---------------------|
| Mint | Mint  | `#A8FBD3` | `rgb(168, 251, 211)` |
| Teal | Teal  | `#4FB7B3` | `rgb(79, 183, 179)`  |
| Blue | Blue  | `#637AB9` | `rgb(99, 122, 185)`  |
| Navy | Navy  | `#31326F` | `rgb(49, 50, 111)`   |

- **Light theme** — Navy as primary accent, Teal for buttons and interactive elements, Mint for containers and highlights.
- **Dark theme** — Mint as primary accent over deep navy surfaces, Teal buttons preserved for consistency.

---

## ✨ Features

- **Login & Registration** — email/password authentication with form validation.
- **Biometric Authentication** — fingerprint / Face ID support via `local_auth`.
- **Token-based Session** — access + refresh tokens with automatic refresh (Dio interceptors).
- **Profile Management** — view, edit profile name, change password.
- **Auto-logout on Inactivity** — configurable timeout that logs the user out automatically.
- **Remember Me** — persists session across app restarts using `flutter_secure_storage`.
- **Mock Backend** — built-in mock server interceptor for running without a real API.
- **Clean Architecture** — feature-based folder structure with BLoC state management.

---

## 🏗 Architecture

```
lib/
├── core/
│   ├── constants/      # API endpoints, app color palette
│   ├── di/             # Dependency injection (get_it)
│   ├── error/          # Failure & exception models
│   ├── mock/           # Mock auth server interceptor
│   ├── network/        # Dio client & token interceptor
│   ├── router/         # GoRouter navigation
│   ├── storage/        # Secure & shared prefs storage
│   └── theme/          # AppTheme (light & dark)
├── features/
│   ├── auth/           # Login, Register (data → domain → presentation)
│   └── main_feature/   # Profile, Edit Profile, Change Password
├── shared/
│   ├── models/         # User model
│   ├── services/       # Inactivity service
│   └── widgets/        # CustomButton, CustomTextField, LoadingOverlay
└── main.dart
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK **≥ 3.9.2**
- Dart **≥ 3.0**

### Installation

```bash
git clone <repo-url>
cd authorization_system
flutter pub get
flutter run
```

### Test Credentials (mock server)

| Field    | Value              |
|----------|--------------------|
| Email    | `test@example.com` |
| Password | `password123`      |

---

## 📦 Key Dependencies

| Package                 | Purpose                            |
|-------------------------|------------------------------------|
| `flutter_bloc`          | State management (BLoC pattern)    |
| `go_router`             | Declarative routing                |
| `dio`                   | HTTP client with interceptors      |
| `flutter_secure_storage`| Encrypted token storage            |
| `get_it`                | Service locator / DI               |
| `local_auth`            | Biometric authentication           |
| `equatable`             | Value equality for states & events |
| `shared_preferences`    | Lightweight key-value storage      |

---

## 📄 License

This project is provided as-is for educational and demonstration purposes.
