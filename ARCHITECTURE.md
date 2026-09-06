# memer.in — Architecture Document

This document describes the technical architecture of the **memer.in** Flutter application: how the layers are structured, how data flows, how state is managed, and how the major cross-cutting concerns (auth, real-time, navigation, theming) are handled.

---

## Table of Contents

1. [Architectural Overview](#1-architectural-overview)
2. [Layer Diagram](#2-layer-diagram)
3. [Feature Module Anatomy](#3-feature-module-anatomy)
4. [State Management — BLoC Pattern](#4-state-management--bloc-pattern)
5. [Data Flow Diagram](#5-data-flow-diagram)
6. [Networking Layer](#6-networking-layer)
7. [Authentication Flow](#7-authentication-flow)
8. [Real-time Communication](#8-real-time-communication)
9. [Navigation Architecture](#9-navigation-architecture)
10. [Theming System](#10-theming-system)
11. [Data Models](#11-data-models)
12. [Dependency Injection Approach](#12-dependency-injection-approach)

---

## 1. Architectural Overview

memer.in is structured around three guiding principles:

- **Feature-first organisation** — each product feature (auth, home, post, profile, …) owns all of its layers (BLoC, data, presentation) in one cohesive folder. There are no god-level `screens/` or `repositories/` directories.
- **Unidirectional data flow** — UI emits events → BLoC processes them → state is emitted → UI rebuilds. No state leaks backwards.
- **Shared core as a library** — infrastructure that is genuinely cross-feature (HTTP client, local storage, models, shared widgets, routing, theming) lives in `lib/core/` and is consumed by any feature that needs it.

```
lib/
├── core/          # Infrastructure, shared models, router, services
└── features/      # One directory per product feature
```

---

## 2. Layer Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        Presentation Layer                        │
│   Screens ─── Widgets ─── Dialogs ─── Shared Post Card widgets  │
│                     (BlocBuilder / BlocListener)                 │
└──────────────────────────┬──────────────────────────────────────┘
                           │ Events ↑ / States ↓
┌──────────────────────────▼──────────────────────────────────────┐
│                        BLoC / Cubit Layer                        │
│   Feature BLoCs (HomeBloc, AuthBloc, …)                         │
│   Core Cubits (AppUserCubit, AppThemeCubit)                     │
└──────────────────────────┬──────────────────────────────────────┘
                           │ async calls
┌──────────────────────────▼──────────────────────────────────────┐
│                       Repository Layer                           │
│   Business logic, error mapping, token-refresh middleware        │
└──────────────────────────┬──────────────────────────────────────┘
                           │ raw HTTP / storage calls
┌──────────────────────────▼──────────────────────────────────────┐
│                      Data Provider Layer                         │
│   Feature Providers (AuthProvider, HomeProvider, …)             │
│   ApiRequests singleton ─── LocalStorageProvider                │
└──────────────────────────┬──────────────────────────────────────┘
                           │ network / disk
┌──────────────────────────▼──────────────────────────────────────┐
│                       External Systems                           │
│   REST API (vps.memer.in/api/v1)   SharedPreferences            │
│   Socket.IO (vps.memer.in)         Firebase / FCM               │
└─────────────────────────────────────────────────────────────────┘
```

---

## 3. Feature Module Anatomy

Every feature follows the same internal folder contract:

```
features/<feature>/
├── bloc/
│   ├── <feature>_bloc.dart     # BLoC class; registers event handlers
│   ├── <feature>_event.dart    # Sealed class hierarchy of events
│   └── <feature>_state.dart    # Sealed class hierarchy of states
├── data/
│   ├── data_providers/
│   │   └── <feature>_provider.dart   # Raw HTTP calls via ApiRequests
│   ├── models/                        # Feature-specific request/response DTOs
│   └── repository/
│       └── <feature>_repository.dart # Business logic + error mapping
└── presentation/
    ├── screens/                       # Full-page widgets (routed by GoRouter)
    └── widgets/                       # Composable sub-widgets for that feature
```

### Responsibilities per sub-layer

| Sub-layer | Responsibility | May import |
|---|---|---|
| `data_providers/` | Construct HTTP request, return raw decoded Map | `ApiRequests`, `Config` |
| `repository/` | Validate response, map to domain models, throw typed errors | Provider, `core/shared/model/` |
| `bloc/` | Orchestrate async calls, emit UI states | Repository, Core Cubits |
| `screens/` | Compose widgets, read from BLoC, navigate | BLoC, shared widgets |
| `widgets/` | Stateless/stateful UI pieces | BLoC (read-only), shared widgets |

---

## 4. State Management — BLoC Pattern

### Core Cubits (app-wide)

| Cubit | State | Purpose |
|---|---|---|
| `AppUserCubit` | `AppUserInitialState` / `AppUserLoggedInState(UserModel)` | Single source of truth for the signed-in user across the entire widget tree |
| `AppThemeCubit` | `AppThemeState(ThemeMode)` | Persists and broadcasts the active theme mode |

Both are provided at the root `MultiBlocListener` in `main.dart`, making them accessible to every feature without passing them down manually.

### Feature BLoCs

Each feature has its own BLoC. Events are `sealed` classes and states are `sealed` classes — exhaustive pattern matching is enforced at compile time.

#### Generic Event → State flow

```
UI Widget
  │
  │  context.read<XBloc>().add(XSomeEvent(...))
  ▼
XBloc.on<XSomeEvent>(handler)
  │
  │  emit(XLoadingState())
  │  final result = await _repository.doSomething(...)
  │  emit(XSuccessState(result))   or   emit(XFailureState(error))
  ▼
BlocBuilder<XBloc, XState>
  │
  └── rebuilds widget tree with new state
```

#### Example — Auth BLoC

```
Events:
  AuthLoginRequestedEvent(email, password)
  AuthSignupRequestedEvent(name, username, email, password1, password2)
  AuthCheckSessionEvent()

States:
  AuthInitialState
  AuthLoadingState
  AuthFailureState(String error)
  AuthSuccessState(String message)
  AuthLoggedUserState(UserModel)

Flow on login:
  AuthLoginRequestedEvent
    → emit AuthLoadingState
    → _authRepository.login(email, password)
    → save tokens to LocalStorageProvider
    → dispatch AuthCheckSessionEvent
    → _authRepository.getCurrentUser(token)
    → _appUserCubit.addUser(user)      ← cross-cubit update
    → emit AuthSuccessState
    → GoRouter redirect fires → /home
```

#### Example — Like BLoC (domain action)

`LikeBloc` lives under `features/domains/posts/like/` and is kept separate from any feature BLoC so that liking a post works identically whether the user is on the feed, the post detail screen, or a profile page. The widget emits `LikeEvent(postId)` and `LikeBloc` calls `DomainPostRepository`.

---

## 5. Data Flow Diagram

```
User taps "Like" on a post card
        │
        ▼
PostWidgetButton  →  context.read<LikeBloc>().add(LikePostEvent(postId))
        │
        ▼
LikeBloc.on<LikePostEvent>
        │
        ▼
DomainPostRepository.likePost(postId)
        │
        ▼
DomainPostProvider.likePost(postId)
        │  POST /api/v1/posts/{id}/like
        ▼
ApiRequests.apiPostRequest(uri)
        │  adds Bearer token from LocalStorageProvider
        ▼
REST API  →  200 OK
        │
        ▼  (response bubbles back up)
LikeBloc  →  emit LikeSuccessState(updatedPost)
        │
        ▼
BlocBuilder rebuilds PostCard with new like_count / is_liked
```

---

## 6. Networking Layer

### Class hierarchy

```
BaseApiRequest (abstract)
  └── ApiRequests (singleton)
```

`ApiRequests` is a **singleton** — the single `http.Client` instance is created once and reused for connection pooling.

### Supported request types

| Method | Use case |
|---|---|
| `apiGetRequest` | Read-only data fetching |
| `apiPostRequest` | JSON body mutations; sets `Content-Type: application/json` and `X-Client-Type: mobile` |
| `apiPutRequest` | Full resource replacement |
| `apiPatchRequest` | Partial updates |
| `apiDeleteRequest` | Resource deletion |
| `apiPostMultipartRequest` | File uploads (images/video); MIME type auto-detected via `mime` package |

### Authorization header injection

Every request method calls `getAccessToken()` before dispatching, which reads the JWT from `LocalStorageProvider` and merges `Authorization: Bearer <token>` into the headers. No request needs to manually carry the token.

### Token refresh middleware

`withTokenRefresh()` in `core/shared/middlewares/refresh_token_request.dart` wraps repository calls. If the API returns a 401, it calls `CoreAuthProvider.refreshToken()` to obtain a new access token, then retries the original call transparently.

### Error handling

`matchStatusCode` / `checkServerException` in `core/shared/utils/` translate HTTP error bodies into typed Dart exceptions (`UnAuthorizedError`, `BadRequestError`, etc.) that BLoCs can catch with specific `on<XError>` handlers.

---

## 7. Authentication Flow

### Session bootstrap (cold start)

```
main()
  └── LocalStorageProvider.init()
        │
        ▼
MemerIn widget builds → MultiBlocListener
  └── AuthBloc created → dispatches AuthCheckSessionEvent()
        │
        ├── token is null → stay on /login
        │
        └── token present
              └── AuthRepository.getCurrentUser(token)
                    └── withTokenRefresh(...)
                          ├── success → _appUserCubit.addUser(user)
                          │             GoRouter redirect → /home
                          └── 401     → emit AuthFailureState → stay /login
```

### Login sequence

```
LoginScreen → AuthLoginRequestedEvent(email, password)
  └── AuthBloc
        ├── emit AuthLoadingState
        ├── AuthRepository.login(email, password)
        │     └── POST /auth/login → { access_token, refresh_token }
        ├── LocalStorageProvider.setAccessToken(token)
        ├── LocalStorageProvider.setRefreshToken(token)
        ├── dispatch AuthCheckSessionEvent  (load full UserModel)
        └── emit AuthSuccessState
              └── GoRouter redirect: isLoggedIn && isAuthRoute → /home
```

### OTP verification

After signup, the user is navigated to `/otp` with the email passed as `extra` in GoRouter. The OTP screen calls a separate verification endpoint and redirects to login on success.

### Token storage

Tokens are stored as plain strings under the keys `access-token` and `refresh-token` in `SharedPreferences`. `LocalStorageProvider.clearTokens()` wipes both on logout.

### Route guard

GoRouter's `redirect` callback runs on every navigation. It checks `LocalStorageProvider.getAccessToken`:
- Logged-in user on an auth route → redirect to `/home`
- Unauthenticated user on a protected route → redirect to `/login`

---

## 8. Real-time Communication

### WebSocketIo singleton

```dart
// Instantiated once in main()
WebSocketIo();
```

Connects to `ws://vps.memer.in` using the `socket_io_client` package with the `websocket` transport.

### Event listeners

| Event | Current behaviour |
|---|---|
| `connect` | Confirms connection, emits a `my event` handshake |
| `message` | Logs payload (notification hook ready to wire up) |
| `on_message` | Parses `{ message: String }` — local notification stub present |
| `on_broadcast` | Logs broadcast data |
| `fromServer` | Logs server-push data |
| `disconnect` | Logs disconnection |

The local notification call inside `on_message` is stubbed out (`LocalNotification().showNotification(...)`) and ready to be activated once Firebase is fully configured.

### Future extension

Because `WebSocketIo` is a singleton, any feature BLoC can gain a reference to `socket` and listen for targeted events (e.g., live like-count updates, DM delivery receipts) without re-establishing the connection.

---

## 9. Navigation Architecture

### Router configuration

The app uses `GoRouter` (`^17.3.0`) configured in `lib/core/router/router.dart`. A `GlobalKey<NavigatorState>` is held at the root navigator level.

### Tab shell (StatefulShellRoute)

The five primary tabs are wrapped in a `StatefulShellRoute.indexedStack`, which preserves the navigation stack and scroll position of each tab independently:

```
StatefulShellRoute (MainNavigationScreen)
  ├── Branch 0  /home          → HomeScreen
  ├── Branch 1  /search        → SearchScreen
  ├── Branch 2  /notification  → NotificationPage
  ├── Branch 3  /collection    → CollectionScreen
  └── Branch 4  /profile       → ProfileScreen("current_user")
```

`MainNavigationScreen` receives the `StatefulNavigationShell` and renders the active branch alongside the bottom navigation bar. `NavigationBloc` tracks the active tab index.

### Route catalogue

| Path | Screen | Notes |
|---|---|---|
| `/home` | `HomeScreen` | Tab 0 |
| `/search` | `SearchScreen` | Tab 1 |
| `/notification` | `NotificationPage` | Tab 2 |
| `/collection` | `CollectionScreen` | Tab 3 |
| `/profile` | `ProfileScreen` | Tab 4 (own profile) |
| `/profile/:username` | `ProfileScreen(username)` | Any user's profile |
| `/post` | `PostScreen` | Requires `PostModel` as `extra` |
| `/post/upload` | `UploadPostScreen` | |
| `/bookmarks` | `BookmarksScreen` | |
| `/search/result` | `SearchResultScreen` | Requires query string as `extra` |
| `/login` | `LoginScreen` | |
| `/signup` | `SignupScreen` | |
| `/otp` | `OtpVerifyScreen` | Requires email as `extra` |

### Passing data between routes

Complex objects (e.g., `PostModel`) are passed via GoRouter's `extra` parameter. Primitive route parameters (e.g., `:username`) use path parameters.

---

## 10. Theming System

### Color palette

```dart
// lib/core/themes/app_colors.dart
class AppColors {
  static const Color primaryColor     = Colors.purple;
  static const Color accentColor      = Color(0xFFFFC107);  // amber
  static const Color backgroundColor  = Color(0xFFF5F5F5);
  static const Color textColor        = Color(0xFF333333);
  static const Color grayColor        = Color.fromARGB(255, 117, 111, 111);
}
```

### Typography

| Family | Use |
|---|---|
| `Schyler` (Epilogue TTF) | Display / headline text |
| `Manrope` | Body text, labels |

### Theme switching

`AppThemeCubit` holds the current `ThemeMode` and persists changes to `SharedPreferences` via `LocalStorageProvider.setThemeMode()`. On next cold start, `AppThemeCubit` initialises with `LocalStorageProvider.getTheme` — which defaults to `ThemeMode.system` if no preference has been saved.

`MaterialApp.router` consumes both `lightTheme` and `darkTheme` from `lib/core/themes/theme.dart`, switching between them reactively via `BlocBuilder<AppThemeCubit, AppThemeState>`.

---

## 11. Data Models

### PostModel

Lives in `lib/core/shared/model/post_model.dart`. Used throughout the app wherever a post needs to be rendered or passed between routes.

| Field | Type | Notes |
|---|---|---|
| `post_id` | `int` | Unique post identifier |
| `text` | `String?` | Caption / meme text |
| `replaying_to` | `List<String>?` | Usernames this post is replying to |
| `post_media_url` | `String?` | CDN URL of the media attachment |
| `is_liked` | `bool` | Like state for the current user |
| `like_count` | `int` | |
| `is_bookmarked` | `bool` | Bookmark state for the current user |
| `bookmark_count` | `int` | |
| `is_reposted` | `bool` | Repost state for the current user |
| `repost_count` | `int` | |
| `replies_count` | `int` | |
| `created_at` | `DateTime` | Parsed from UTC, converted `.toLocal()` |
| `visibility` | `bool` | Public vs. restricted |
| `file_type` | `String?` | e.g., `"image"`, `"video"` |
| `file_extension` | `String?` | e.g., `"jpg"`, `"mp4"` |
| `user` | `User` | Inline author snapshot (see below) |

### User (inline author snapshot)

Embedded inside `PostModel` — represents the post author at the time of fetching.

| Field | Type |
|---|---|
| `userId` | `int` |
| `username` | `String` |
| `name` | `String?` |
| `profileImgUrl` | `String` |

### UserModel (full profile)

Lives in `lib/core/shared/model/user_model.dart`. Used for profile pages and stored in `AppUserCubit`.

| Field | Type | Notes |
|---|---|---|
| `user_id` | `int` | |
| `name` | `String?` | Display name |
| `username` | `String` | Handle |
| `bio` | `String?` | |
| `country` | `String` | Defaults to `"Unknown"` |
| `follower_count` | `int` | |
| `following_count` | `int` | |
| `is_following` | `bool` | Relative to the signed-in user |
| `profile_img_url` | `String` | |
| `join_date` | `DateTime` | Parsed from UTC |
| `posts` | `List<PostModel>` | Profile's post grid |

### Feature-scoped models

Features may define additional DTOs under their own `data/models/` directories. Examples:

- `features/post/data/models/ui/upload_post_model.dart` — upload form data
- `features/search/data/models/domain/trending_hashtag_model.dart` — search surface
- `features/notification/data/models/domain/` — typed notification payloads (follow, like, mention, reply)
- `features/collection/data/models/collection_model.dart` — saved collection metadata
- `features/bookmarks/data/models/bookmarks_model.dart` — bookmarked post list

---

## 12. Dependency Injection Approach

The app uses **flutter_bloc's `RepositoryProvider` / `BlocProvider`** as its DI mechanism — no external DI library.

### Wiring in `main.dart`

All providers are registered at the root of the widget tree in a single `MultiRepositoryProvider + MultiBlocListener` structure:

```
MultiRepositoryProvider
  ├── RepositoryProvider(AuthRepository)
  ├── RepositoryProvider(ProfileRepository)
  ├── RepositoryProvider(HomeRepository)
  ├── RepositoryProvider(PostRepository)
  ├── RepositoryProvider(NotificationRepository)
  ├── RepositoryProvider(SearchRepository)
  ├── RepositoryProvider(CollectionRepository)
  └── RepositoryProvider(DomainPostRepository)

MultiBlocListener (inside MultiRepositoryProvider)
  ├── BlocProvider(AppUserCubit)
  ├── BlocProvider(AppThemeCubit)
  ├── BlocProvider(AuthBloc)          ← injects AuthRepository + AppUserCubit
  ├── BlocProvider(HomeBloc)          ← lazy: false (pre-loads feed)
  ├── BlocProvider(ProfileBloc)
  ├── BlocProvider(NavigationBloc)
  ├── BlocProvider(PostBloc)
  ├── BlocProvider(NotificationBloc)
  ├── BlocProvider(SearchBloc)
  ├── BlocProvider(CollectionBloc)
  └── BlocProvider(LikeBloc)          ← injects DomainPostRepository
```

### Consumption pattern

Features access their dependencies via `context.read<T>()` inside BLoC constructors (provided at build time) or `context.watch<T>()` / `BlocBuilder` inside widgets. No service locator or global singletons are used for business logic objects.

### Singletons

Two infrastructure objects are genuine singletons (not managed by the DI tree):

| Singleton | How |
|---|---|
| `ApiRequests` | Dart factory constructor returns `_instance` |
| `WebSocketIo` | Instantiated once in `main()` before `runApp` |
| `LocalStorageProvider` | Static class; `init()` called in `main()` |

These are intentionally outside the DI tree because they represent I/O infrastructure with no testable business logic and no need for substitution in the normal app lifecycle.
