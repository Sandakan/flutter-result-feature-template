# Best Flutter Template

A state-of-the-art Flutter starter template incorporating clean architecture, reactive state boundaries, localized error handling, type-safe routing, and code-generation.

## 🚀 Key Features

- **Clean Architecture (Feature-First)**: Segmented directory structure separating core modules, global data layers, and localized screen features.
- **Riverpod State Management**: Uses modern code-generation (`riverpod_generator`) for optimized orchestration layers and data stream caching.
- **Type-safe Routing**: Utilizes GoRouter and `go_router_builder` for type-safe parameter passing and declarative navigation.
- **Reactive Forms**: Form control and validation handling via `reactive_forms`.
- **Sealed Result Pattern**: Operational failures treated as type-safe data rather than runtime exceptions.
- **Global Network Layer**: Preconfigured `Dio` client provider located in `lib/src/data`.
- **Type-safe Assets**: Automated asset code-generation using `flutter_gen`.
- **Localizations**: Standard Flutter internationalization (`flutter_localizations`) configured with local directory target generation.

---

## 📂 Project Directory Structure

```
lib/
├── l10n/
│   └── app_en.arb              # English translation definitions
├── main.dart                   # Application bootstrap entrypoint
└── src/
    ├── app.dart                # MaterialApp config (Router & Localizations)
    ├── core/
    │   ├── exceptions/
    │   │   └── app_exception.dart # Localized domain exceptions
    │   ├── localization/
    │   │   └── app_localizations.dart # Generated localization classes
    │   ├── routing/
    │   │   └── routing.dart    # Type-safe GoRouter configurations
    │   └── utils/
    │       └── result.dart     # Result monad (Success/Failure)
    ├── data/
    │   └── dio_client.dart     # Configured global Dio provider
    └── features/
        └── foods/              # Example Module
            ├── data_providers/
            │   ├── food.dart   # Model representation
            │   └── food_repository.dart # Local repository with streams & network
            ├── screen_notifiers/
            │   └── food_screen_notifier.dart # Riverpod orchestrator
            ├── screen_states/
            │   └── food_screen_state.dart # Freezed UI model
            └── screens/
                └── food_screen.dart # Interactive View (Drivers & Drafts)
```

---

## 🛠️ Code Generation & Commands

To get dependencies and build all the generated files:

```bash
# 1. Fetch package dependencies
flutter pub get

# 2. Generate localizations
flutter gen-l10n

# 3. Generate assets (must install fluttergen globally first)
dart pub global activate flutter_gen
fluttergen

# 4. Generate freezed, json_serializable, riverpod, and routes
dart run build_runner build --delete-conflicting-outputs
```

## 🧪 Running Tests & Analysis

```bash
# Run static analysis
flutter analyze

# Run unit and widget tests
flutter test
```
