# Session 6 Navigation App

A Flutter application demonstrating **Session 6 topics**: Navigation, App Flow, Auth-driven routing, and State-driven navigation using `flutter_bloc` (Bloc pattern).

## Topics Demonstrated

### 1. Navigation
- Named routes for clear navigation structure
- Navigation guards based on authentication state
- Centralized navigation logic

### 2. App Flow
- **Splash Screen**: Shown during app initialization while checking auth status
- **Login Flow**: User authentication with email/password
- **Home Flow**: Authenticated users see posts list
- **Logout Flow**: Clears session and returns to login

### 3. Auth-driven Routing / Guards
- Navigation is controlled by authentication state
- Authenticated users → HomePage
- Unauthenticated users → LoginPage
- Automatic navigation on state changes

### 4. State-driven Navigation using flutter_bloc
- **Bloc Pattern** (NOT Cubit): Uses Events and States
- **BlocListener** in `AppRoot` reacts to auth state changes
- Navigation happens automatically when state changes
- UI widgets dispatch events, not navigation commands

## Architecture

This app reuses code patterns and architecture from `../posts_bloc`:

### Folder Structure
```
lib/
  core/
    config/          # App configuration (base URL, endpoints)
    network/         # Dio client and API exception handling
    storage/          # Token storage using secure storage
    utils/            # Utility classes (debouncer, etc.)
  features/
    auth/
      bloc/           # AuthBloc, events, states
      ui/              # LoginPage, SplashPage
      services/        # AuthService (API calls)
      models/          # User, AuthResponse
    posts/
      bloc/            # PostsBloc, events, states
      ui/              # PostsPage, HomePage, widgets
      services/        # PostsApiService
      models/          # Post, PostsResponse
  app_root.dart        # State-driven navigation logic
  main.dart            # App entry point
```

### Key Design Principles

1. **Bloc Pattern**: Events represent user intent, Bloc maps Events → States
2. **No Business Logic in UI**: UI widgets only dispatch events and display state
3. **No API Calls in UI**: All API calls happen in service layer, called by Bloc
4. **State-driven Navigation**: Navigation happens in ONE place (`AppRoot`) using `BlocListener`
5. **Separation of Concerns**: Clear separation between UI, business logic, and data layer

## How to Run

1. **Install dependencies**:
   ```bash
   cd session6_navigation_app
   flutter pub get
   ```

2. **Run the app**:
   ```bash
   flutter run
   ```

## Navigation Logic

The navigation logic lives in **`lib/app_root.dart`**:

```dart
BlocListener<AuthBloc, AuthState>(
  listener: (context, state) {
    if (state is Authenticated) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else if (state is Unauthenticated) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  },
  ...
)
```

### Why Navigation is State-driven

1. **Centralized Logic**: All navigation decisions are in one place (`AppRoot`)
2. **Automatic Updates**: Navigation happens automatically when auth state changes
3. **No UI Coupling**: UI widgets don't need to know about routes - they just dispatch events
4. **Testable**: Navigation logic can be tested independently of UI
5. **Maintainable**: Changes to navigation flow only require changes in one file

### How Auth State Controls App Flow

1. **App Startup**:
   - `AppStarted` event is dispatched in `main.dart`
   - `AuthBloc` checks stored token → emits `AuthChecking` → `Authenticated` or `Unauthenticated`
   - `AppRoot`'s `BlocListener` reacts and navigates accordingly

2. **Login**:
   - User enters credentials → `LoginSubmitted` event dispatched
   - `AuthBloc` calls `AuthService.login()` → saves token → emits `Authenticated`
   - `AppRoot`'s `BlocListener` navigates to HomePage

3. **Logout**:
   - User clicks logout → `LogoutRequested` event dispatched
   - `AuthBloc` clears token → emits `Unauthenticated`
   - `AppRoot`'s `BlocListener` navigates to LoginPage

## Features

### Authentication
- Email/password login
- Token-based authentication
- Secure token storage using `flutter_secure_storage`
- Mock authentication fallback (if API unavailable)

### Posts Feature
- Paginated posts list
- Search functionality with debouncing
- Load more posts (pagination)
- Pull-to-refresh
- Error handling with retry

## Dependencies

- `flutter_bloc: ^8.1.3` - State management (Bloc pattern)
- `dio: ^5.4.0` - HTTP client
- `equatable: ^2.0.5` - State equality
- `cached_network_image: ^3.3.0` - Image caching
- `flutter_secure_storage: ^9.0.0` - Secure token storage
- `shared_preferences: ^2.2.2` - Local storage (if needed)

## Code Comments

The code includes extensive comments explaining:
- Why navigation is state-driven
- How auth state controls app flow
- Where navigation logic lives
- How events map to state changes

## Notes

- If the API endpoints are not available, the app uses mock authentication
- Accepts any non-empty email/password for demo purposes
- All navigation is handled automatically based on auth state
