# memer.in

<!-- Badges -->
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Dart SDK](https://img.shields.io/badge/Dart_SDK-%5E3.12.0-0175C2?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)
![Build Status](https://img.shields.io/badge/Build-Passing-brightgreen)

> A mobile-first social meme-sharing platform. Post memes, react to them, build collections, and connect with other creators — all in one place.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Screenshots](#screenshots)
- [Tech Stack](#tech-stack)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
  - [Running the App](#running-the-app)
- [Project Structure](#project-structure)
- [Configuration](#configuration)
- [Contributing](#contributing)
- [License](#license)

---

## Overview

**memer.in** is a Flutter-based social media app designed for meme culture. Users can discover trending memes on their feed, post image or video content, engage through likes/reposts/replies, organize their saved content into named collections, and stay connected through real-time notifications.

The app uses a clean **feature-first architecture** with the **BLoC pattern** for state management, **go_router** for declarative navigation, a custom HTTP client for REST API calls, and **Socket.IO** for real-time updates.

---

## Features

| Feature | Description |
|---|---|
| **Authentication** | Sign up, log in, OTP email verification |
| **Home Feed** | Infinite-scroll feed of meme posts |
| **Post Viewer** | Full post view with replies thread |
| **Upload Post** | Create posts with image/video from camera or gallery |
| **Like & Repost** | One-tap like and repost with live counters |
| **Bookmarks** | Save posts for later, accessible from the drawer |
| **Collections** | Playlist-style groups to organise saved posts |
| **User Profile** | Sliver-header profile page with posts grid and follow/unfollow |
| **Search** | Full-text search with autocomplete, user results, and trending hashtags |
| **Notifications** | Aggregated feed of likes, replies, follows, and mentions |
| **Real-time Updates** | Socket.IO push for live activity |
| **Push Notifications** | Firebase Messaging + local notifications |
| **Theming** | Light and dark modes, persisted across sessions |
| **Settings** | App preferences and account management |

---

## Screenshots

> _Screenshots coming soon._

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | [Flutter](https://flutter.dev) (Dart SDK `^3.12.0`) |
| State Management | [flutter_bloc](https://pub.dev/packages/flutter_bloc) `^9.1.1` + BLoC pattern |
| Navigation | [go_router](https://pub.dev/packages/go_router) `^17.3.0` with `StatefulShellRoute` |
| HTTP Client | [http](https://pub.dev/packages/http) `^1.6.0` — custom `ApiRequests` singleton |
| Real-time | [socket_io_client](https://pub.dev/packages/socket_io_client) `^3.1.6` |
| Push Notifications | [firebase_messaging](https://pub.dev/packages/firebase_messaging) + [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) |
| Local Storage | [shared_preferences](https://pub.dev/packages/shared_preferences) `^2.5.5` |
| Image Caching | [cached_network_image_ce](https://pub.dev/packages/cached_network_image_ce) `^4.6.4` |
| Video Playback | [video_player](https://pub.dev/packages/video_player) `^2.11.1` |
| Camera | [camera](https://pub.dev/packages/camera) `^0.12.0+1` |
| Icons | [lucide_icons_flutter](https://pub.dev/packages/lucide_icons_flutter) `^3.1.14+2` |
| Equality | [equatable](https://pub.dev/packages/equatable) `^2.0.8` |
| Permissions | [permission_handler](https://pub.dev/packages/permission_handler) `^12.0.3` |
| Fonts | Epilogue (Schyler family), Manrope |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) — stable channel, version compatible with Dart SDK `^3.12.0`
- [Dart SDK](https://dart.dev/get-dart) `^3.12.0`
- Android Studio / Xcode (for emulator or device deployment)
- A Firebase project with `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) configured
- Access to the backend at `http://vps.memer.in/api/v1`

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/your-org/memer_in.git
   cd memer_in
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Configure Firebase**

   Place your Firebase configuration files in the correct locations:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`

   Then run:

   ```bash
   flutterfire configure
   ```

4. **Verify asset paths** (fonts and icons are bundled under `assets/`)

   ```bash
   flutter pub run build_runner build  # only if code generation is used
   ```

### Running the App

```bash
# Run on a connected device or emulator
flutter run

# Run on a specific device
flutter run -d <device_id>

# Build a release APK
flutter build apk --release

# Build a release iOS IPA
flutter build ipa --release
```

---

## Project Structure

```
memer_in/
├── assets/
│   ├── fonts/                      # Epilogue (Schyler) and Manrope TTF files
│   ├── icons/                      # App icon assets
│   └── mascots/                    # Mascot illustration assets
├── lib/
│   ├── main.dart                   # App entry point, DI setup, MultiBlocProvider
│   ├── firebase_options.dart       # Generated Firebase configuration
│   │
│   ├── core/                       # App-wide shared infrastructure
│   │   ├── constants/
│   │   │   └── config.dart         # Base API URL, environment constants
│   │   ├── cubits/
│   │   │   ├── app_user_cubit.dart # Global signed-in user state
│   │   │   ├── app_user_state.dart
│   │   │   ├── app_theme_cubit.dart# Light/dark theme management
│   │   │   └── app_theme_state.dart
│   │   ├── data/
│   │   │   ├── auth_provider/
│   │   │   │   └── core_auth_provider.dart  # Token refresh logic
│   │   │   ├── local_provider/
│   │   │   │   └── local_storage_provider.dart  # SharedPreferences wrapper
│   │   │   └── networks/
│   │   │       ├── base_api_request.dart    # Abstract HTTP contract
│   │   │       └── api_request.dart         # Singleton HTTP client impl
│   │   ├── router/
│   │   │   ├── router.dart         # GoRouter config with redirect guards
│   │   │   └── routes.dart         # Route path constants
│   │   ├── services/
│   │   │   ├── web_socket_io.dart  # Socket.IO singleton
│   │   │   └── local_notification_services.dart
│   │   ├── shared/
│   │   │   ├── middlewares/
│   │   │   │   └── refresh_token_request.dart  # Token refresh middleware
│   │   │   ├── model/
│   │   │   │   ├── post_model.dart  # PostModel + inline User
│   │   │   │   └── user_model.dart  # Full UserModel
│   │   │   ├── utils/
│   │   │   │   ├── app_errors.dart
│   │   │   │   ├── disk_media_files.dart
│   │   │   │   ├── format_date.dart
│   │   │   │   ├── handle_permission.dart
│   │   │   │   └── match_status_code.dart
│   │   │   └── widgets/
│   │   │       ├── post_card/      # Reusable post card components
│   │   │       │   ├── main_post_widget.dart
│   │   │       │   ├── parent_post_widget.dart
│   │   │       │   └── components/
│   │   │       │       ├── post_media_widget.dart
│   │   │       │       ├── post_video_player.dart
│   │   │       │       └── post_widget_button.dart
│   │   │       ├── dialogs/
│   │   │       │   ├── auth_bottom_sheet.dart
│   │   │       │   ├── camera_preview.dart
│   │   │       │   ├── media_picker_fulldialog.dart
│   │   │       │   ├── post_option_sheet.dart
│   │   │       │   ├── repost_bottom_sheet.dart
│   │   │       │   └── share_bottom_sheet.dart
│   │   │       ├── app_drawer_profile.dart
│   │   │       ├── c_icon_button.dart
│   │   │       └── drawer_menu.dart
│   │   └── themes/
│   │       ├── app_colors.dart     # Color palette constants
│   │       └── theme.dart          # lightTheme / darkTheme definitions
│   │
│   └── features/                   # Feature modules (each self-contained)
│       ├── auth/
│       │   ├── bloc/               # AuthBloc, AuthEvent, AuthState
│       │   ├── data/
│       │   │   ├── data_providers/ # AuthProvider (raw HTTP calls)
│       │   │   └── repository/     # AuthRepository (business logic)
│       │   └── presentation/
│       │       ├── screens/        # LoginScreen, SignupScreen, OtpVerifyScreen
│       │       └── widgets/        # Form field widgets, buttons
│       ├── home/
│       │   ├── bloc/               # HomeBloc
│       │   ├── data/
│       │   └── presentation/       # HomeScreen, sliver app bar
│       ├── post/
│       │   ├── bloc/               # PostBloc
│       │   ├── data/               # PostProvider, upload models
│       │   └── presentation/       # PostScreen, UploadPostScreen, MediaPreviewScreen
│       ├── profile/
│       │   ├── bloc/               # ProfileBloc
│       │   ├── data/
│       │   └── presentation/       # ProfileScreen (sliver header)
│       ├── search/
│       │   ├── bloc/               # SearchBloc
│       │   ├── data/               # SearchProvider, models (type, users, hashtags)
│       │   └── presentation/       # SearchScreen, SearchResultScreen
│       ├── notification/
│       │   ├── bloc/               # NotificationBloc
│       │   ├── data/               # NotificationProvider, domain models
│       │   └── presentation/       # NotificationPage, type-specific widgets
│       ├── collection/
│       │   ├── data/               # CollectionProvider, CollectionModel
│       │   └── presentation/
│       │       ├── bloc/           # CollectionBloc
│       │       └── screens/        # CollectionScreen
│       ├── bookmarks/
│       │   ├── data/               # BookmarksProvider, BookmarksModel
│       │   └── presentation/
│       │       ├── bloc/           # BookmarksBloc
│       │       └── screens/        # BookmarksScreen
│       ├── navigation/
│       │   ├── bloc/               # NavigationBloc (bottom tab state)
│       │   └── presentation/       # MainNavigationScreen
│       ├── settings/
│       │   └── presentation/       # SettingScreen
│       └── domains/
│           └── posts/              # Cross-feature post actions
│               ├── bloc/           # DomainPostBloc
│               ├── like/bloc/      # LikeBloc (decoupled like/unlike)
│               └── data/           # DomainPostProvider, DomainPostRepository
│
├── android/
├── ios/
├── test/
├── pubspec.yaml
└── analysis_options.yaml
```

---

## Configuration

The backend base URL and other constants live in `lib/core/constants/config.dart`. To point the app at a different environment, update the values there before building.

```dart
// lib/core/constants/config.dart
class Config {
  static const String BaseApiString      = "http://vps.memer.in/api/v1";
  static const String BaseApiStringOrigin = "http://vps.memer.in";
}
```

Firebase is initialised in `main()` using the generated `firebase_options.dart`. Uncomment the Firebase init block once your `google-services.json` / `GoogleService-Info.plist` files are in place.

---

## Contributing

1. Fork the repository and create a feature branch off `main`.
2. Follow the existing feature-first folder convention — new features go under `lib/features/<feature_name>/`.
3. Keep BLoC events and states in separate `_event.dart` / `_state.dart` part files.
4. Run `flutter analyze` before opening a pull request.
5. Write meaningful commit messages and keep PRs focused.

---

## License

> _License TBD — placeholder for your chosen license (e.g., MIT, Apache 2.0)._

---

