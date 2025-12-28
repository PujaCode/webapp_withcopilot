# Flutter Web App Development Guide

## Architecture Overview
This is a single-page Flutter application targeting web platforms only, structured using MVVM architecture for proper workflow management. The app includes authentication, navigation, and responsive UI.

- **Models**: Data classes like `User` in `lib/models/`.
- **ViewModels**: Business logic with `ChangeNotifier` in `lib/viewmodels/` (e.g., `AuthViewModel`, `MenuViewModel`).
- **Views**: UI screens in `lib/views/` (e.g., `LoginScreen`, `MainScreen` with sidebar).
- **Services**: API and network logic in `lib/services/` (e.g., `AuthService` for authentication API calls).
- **Widgets**: Reusable components in `lib/widgets/`.

Data flows: User interactions trigger ViewModel changes via `Provider`, updating Views reactively. ViewModels use Services for API calls.

## Key Workflows
- **Run in debug mode**: `flutter run -d chrome` launches hot-reload dev server on localhost:8080.
- **Build for production**: `flutter build web` outputs optimized files to `build/web/`.
- **Run tests**: `flutter test` executes widget tests in `test/widget_test.dart`.
- **Add dependencies**: Edit `pubspec.yaml` and run `flutter pub get`.

## Project Conventions
- **MVVM**: Separate concerns - Models for data, ViewModels for logic, Views for UI.
- **State management**: Use `Provider` with `ChangeNotifier` for reactive updates.
- **Responsive UI**: Use `MediaQuery` and `LayoutBuilder`; persistent sidebar on web (>600px width), drawer on mobile.
- **Navigation**: Screen switching via ViewModel state changes, no `Navigator.push` for menu items.
- **Authentication**: API-based login in `AuthViewModel` using `AuthService`; handle loading and errors.
- **API Integration**: Use `http` package for REST API calls in Services; ViewModels manage async states.
- **Theming**: Custom `ThemeData` in `MyApp` with blue color scheme and Material 3.

## Examples
- **Add a new screen**: Create `NewScreen` in `lib/views/`, add case in `MainScreen._getBody()`, update menu in sidebar.
- **Handle user input**: Use `TextEditingController` in View, call ViewModel methods on submit.
- **Add new menu item**: Update `MainScreen._buildSidebar()` and `_getBody()` switch.
- **Make responsive**: Wrap widgets with `LayoutBuilder` to adjust based on constraints.
- **Integrate API**: Create service in `lib/services/`, call from ViewModel with try/catch, update loading/error states.

## Dependencies
- Core: `flutter` SDK
- State: `provider: ^6.1.2`
- Network: `http: ^1.6.0`
- Icons: `cupertino_icons: ^1.0.8`
- Linting: `flutter_lints: ^6.0.0` (dev)

No external APIs; self-contained with mock authentication (username: admin, password: password). Replace with real API endpoints in `AuthService`.
