# Kitabi — Books Explorer App (Flutter Final Project)

A simple, clean, and easy-to-study **Books App** built with Flutter that follows every requirement and guideline of the Flutter Final Project.

## App Idea
**Kitabi** lets readers sign in, search and browse thousands of real books from the **Open Library API**, save favorite books locally, write personal reading notes, switch between **Light/Dark Mode** and **English/Arabic**, and ask an **AI Book Assistant** for quick summaries or recommendations.

## Screenshots
> Add screenshots from your device or emulator inside a `screenshots/` folder once you run the app:
> - Login / Onboarding Screen
> - Home Discovery Screen (Featured Grid + Paginated Books List)
> - Book Details Screen (Hero Cover + Reading Note Form + AI Assistant)
> - Favorites & Settings Screens

## Features & Requirements Covered
### Core Requirements
- **Multiple Screens & Navigation (`go_router`)**:
  - 5 screens: `/login`, `/home`, `/details`, `/favorites`, `/settings`.
  - Passes the selected `Book` object from list/grid items to `BookDetailsScreen` via `extra`.
  - **Route Guard (`redirect`)**: Unauthenticated users are automatically redirected to `/login`; logged-in users cannot return to `/login` unless they log out.
- **Layouts & Responsive UI**:
  - Uses `Row`, `Column`, `Stack`, `ListView.builder`, and `GridView.builder` (with `LayoutBuilder` adapting grid columns to screen width).
- **Forms & Validation**:
  - Login form (`Form`, `TextFormField`, `GlobalKey<FormState>`) with clear name and email validation errors.
  - Personal reading note form on the details screen.
- **Networking (`dio`)**:
  - `BooksService` uses `Dio` (`GET`) to fetch paginated books from `https://openlibrary.org/search.json`.
  - `AiService` uses `Dio` (`POST`) for Gemini AI questions (with a built-in smart local insight fallback if no API key is entered).
  - Handles **loading**, **error** (mapping `DioExceptionType` to clear messages + Retry button), **empty** state, and **scroll pagination**.
- **Local Storage (`shared_preferences`)**:
  - Persists user session, favorite books, theme mode, language (`en`/`ar`), last search query, optional AI key, and per-book notes across app restarts.
- **Theming & Assets**:
  - Centralized Light & Dark `ThemeData` in `lib/core/theme/app_theme.dart`.
  - Local PNG images in `assets/images/` displayed using `Image.asset`.

### State Management & Bonus Features
- **State Management (`flutter_riverpod`)**:
  - `Provider` for services (`storageServiceProvider`, `booksServiceProvider`, `aiServiceProvider`).
  - `NotifierProvider` for `authProvider`, `booksProvider`, `favoritesProvider`, and `settingsProvider`.
  - `ConsumerWidget` and `ConsumerStatefulWidget` with `ref.watch` and `ref.read`.
  - All API and persistence logic lives in `services/` and `providers/`, keeping UI widgets clean.
- **Bonus Extras Included**:
  - **AI Assistant** (`AiService` + `AiAssistantSheet`)
  - **Dark Mode** switching (persisted)
  - **Arabic / English Localization** with RTL/LTR support (persisted)
  - **Hero & Implicit Animations** (`Hero` on book covers, `AnimatedSwitcher` on favorite icon)
  - **Pull-to-Refresh** (`RefreshIndicator` on Home)
  - **Custom Fonts** (`google_fonts`: `Plus Jakarta Sans` & `Cairo`)
  - **Unit & Widget Tests** (`test/`)

## Packages Used
| Package | Purpose |
| --- | --- |
| `flutter_riverpod` | State management (`Provider`, `NotifierProvider`, `ConsumerWidget`) |
| `go_router` | Declarative navigation, data passing, and `redirect` route guard |
| `dio` | HTTP client for Open Library (`GET`) and Gemini AI (`POST`) |
| `shared_preferences` | Local persistence across app restarts |
| `google_fonts` | Custom typography (`Plus Jakarta Sans` and `Cairo`) |

## Project Structure
```text
lib/
├── main.dart
├── core/
│   ├── constants/app_strings.dart
│   ├── router/app_router.dart
│   └── theme/app_theme.dart
├── models/
│   └── book.dart
├── services/
│   ├── ai_service.dart
│   ├── books_service.dart
│   └── storage_service.dart
├── providers/
│   ├── auth_provider.dart
│   ├── books_provider.dart
│   ├── favorites_provider.dart
│   ├── service_providers.dart
│   └── settings_provider.dart
├── screens/
│   ├── book_details_screen.dart
│   ├── favorites_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   └── settings_screen.dart
└── widgets/
    ├── ai_assistant_sheet.dart
    ├── book_card.dart
    ├── book_cover_image.dart
    ├── featured_book_tile.dart
    └── state_views.dart
```

## How State Flows (Quick Study Guide)
1. `main.dart` initializes `SharedPreferences` once and overrides `sharedPreferencesProvider` inside `ProviderScope`.
2. Services (`StorageService`, `BooksService`, `AiService`) are exposed through simple `Provider`s in `service_providers.dart`.
3. `NotifierProvider`s (`authProvider`, `booksProvider`, `favoritesProvider`, `settingsProvider`) read from those services and update immutable state.
4. Screens use `ref.watch(...)` to rebuild when state changes and `ref.read(...notifier)` inside button callbacks/actions.
5. `routerProvider` listens to `authProvider` via `refreshListenable` and enforces the route guard inside `redirect`.

## Running & Testing
```bash
flutter pub get
flutter test
flutter run
```
