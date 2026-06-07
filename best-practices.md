# Flutter Clean-Architecture Template Guide

This specification defines the directory setup, state boundaries, and data flow pipelines for Flutter projects utilizing Riverpod (Code Generation), Dart 3 Sealed Classes (Result Pattern), GoRouter Builder, Reactive Forms, Dio for Network access, and Localization code generation.

---

## 📂 Directory Structure (Feature-First)

Keep data components, screen-scoped states, and widgets localized within their respective feature folders to minimize cross-directory friction.

```
lib/
├── main.dart                   # App bootstrap entrypoint
└── src/
    ├── app.dart                # MaterialApp core setup
    ├── core/
    │   ├── exceptions/          # AppException, AppErrorCode, and i18n mapping
    │   ├── localization/        # Generated static l10n localization files
    │   ├── routing/             # Type-safe GoRouter configurations & routes
    │   └── utils/               # Sealed Result wrappers
    ├── data/                    # Global network clients (Dio) & data sources
    └── features/                # Feature modules
        └── foods/               # Example Module
            ├── data_providers/  # Raw network caching streams & model
            ├── screen_states/   # Freezed UI layout models
            ├── screen_notifiers/# Riverpod screen orchestrators
            └── screens/         # Flutter widgets & FormGroups
```

---

## 🛠️ Step 1: Core Dependencies (`pubspec.yaml`)

```yaml
dependencies:
  flutter: { sdk: flutter }
  flutter_localizations: { sdk: flutter }
  flutter_riverpod: ^2.6.0
  riverpod_annotation: ^2.3.5
  reactive_forms: ^17.0.0
  go_router: ^14.8.1
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0
  dio: ^5.7.0

dev_dependencies:
  flutter_test: { sdk: flutter }
  flutter_lints: ^6.0.0
  build_runner: ^2.4.11
  riverpod_generator: ^2.4.2
  go_router_builder: 2.8.0
  freezed: ^2.5.7
  json_serializable: ^6.8.0
  flutter_gen: ^5.9.0
```

---

## 🔒 Step 2: Error Tracking & The Result Pattern

We treat operational failures as type-safe data rather than throwing unhandled runtime exceptions.

### 2.1 The Sealed Result Token (`lib/src/core/utils/result.dart`)

```dart
sealed class Result<T, E extends Exception> {
  const Result();
}

class Success<T, E extends Exception> extends Result<T, E> {
  final T data;
  const Success(this.data);
}

class Failure<T, E extends Exception> extends Result<T, E> {
  final E exception;
  const Failure(this.exception);
}
```

### 2.2 Domain Exceptions & UI Localization (`lib/src/core/exceptions/app_exception.dart`)

Repositories return an explicit `AppException` containing an error code token. The UI layer acts as the single translator using an extension method.

```dart
enum AppErrorCode { networkTimeout, duplicateItem, serverError, unauthorized, unknown }

class AppException implements Exception {
  final AppErrorCode code;
  const AppException(this.code);
}

extension AppErrorCodeX on AppErrorCode {
  String localize(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (this) {
      AppErrorCode.networkTimeout => l10n.errorNetworkTimeout,
      AppErrorCode.duplicateItem => l10n.errorDuplicate,
      AppErrorCode.serverError => l10n.errorServer,
      AppErrorCode.unauthorized => l10n.errorUnauthorized,
      AppErrorCode.unknown => l10n.errorUnknown,
    };
  }
}
```

---

## 🧱 Step 3: The State Boundary Rules (No Data Duplication)

Every input metric must be classified into one of two categories to prevent synchronization loops and cursor glitches:

| Type | Classification | Owner | Boundary Rule |
| :--- | :--- | :--- | :--- |
| **Drafts** | Forms, settings input fields, text drafts | Widget State (`FormGroup`) | Riverpod remains blind to character changes. Values are snapshotted and sent over the boundary only when clicking the submit action. |
| **Drivers** | Search queries, live filter chips, category tabs | Riverpod State | The widget maintains no local string state. It pipelines input values upstream instantly using the field's `onChanged` hook. |

---

## 🍳 Step 4: Core Implementation Pattern

This minimized example illustrates how Drivers (Category & Search) update network states, and how Drafts (Forms) pass parameter payloads across the layer boundary.

### 4.1 The Unified Screen State Model

Freezed structures the layout fields, nesting an `AsyncValue` to handle volatile network operations.

```dart
@freezed
class FoodScreenState with _$FoodScreenState {
  const factory FoodScreenState({
    required String searchQuery,                 // Active Driver State
    required AsyncValue<List<Food>> foodsData,   // Network Data State
    required bool isSaving,                      // Form Mutation State
  }) = _FoodScreenState;
}
```

### 4.2 The Notifier (Orchestration Layer)

The notifier reads parameters from the route configuration, coordinates the data repositories, and exposes methods for user events.

```dart
@riverpod
class FoodScreenNotifier extends _$FoodScreenNotifier {
  @override
  FoodScreenState build(String routeCategory) {
    // 1. Watch raw API provider data streams automatically using family parameters
    final apiPlatesAsync = ref.watch(apiPlatesByCategoryProvider(routeCategory));
    
    // 2. Compute a downstream projection using our active Driver filter
    final filteredPlates = apiPlatesAsync.whenData((foods) => 
      foods.where((f) => f.name.contains(stateOrNull?.searchQuery ?? '')).toList());

    return FoodScreenState(
      searchQuery: stateOrNull?.searchQuery ?? '',
      foodsData: filteredPlates,
      isSaving: false,
    );
  }

  void updateSearchQuery(String query) => state = state.copyWith(searchQuery: query);

  Future<Result<String, AppException>> submitNewPlate({required String name, required double priceLkr}) async {
    state = state.copyWith(isSaving: true);
    final result = await ref.read(foodRepositoryProvider).savePlate(name, priceLkr);
    state = state.copyWith(isSaving: false);
    return result;
  }
}
```

### 4.3 The Widget View & Form Boundary

The widget instantiates layout controllers locally and binds the fields.

```dart
class FoodScreen extends ConsumerStatefulWidget {
  final String category;
  const FoodScreen({required this.category, super.key});
  
  @override
  ConsumerState<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends ConsumerState<FoodScreen> {
  late final FormGroup _form; // Local Draft Owner

  @override
  void initState() {
    super.initState();
    _form = FormGroup({
      'name': FormControl<String>(validators: [Validators.required]),
      'price': FormControl<double>(value: 0.0),
    });
  }

  @override
  void dispose() {
    _form.dispose(); // Clean up layout assets to prevent leaks
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(foodScreenNotifierProvider(widget.category));
    final controller = ref.read(foodScreenNotifierProvider(widget.category).notifier);

    return Scaffold(
      body: Column(
        children: [
          // 1. DRIVER INPUT: Forwards keystrokes instantly upstream
          TextField(onChanged: controller.updateSearchQuery),
          
          // 2. DATA PRESENTATION LAYER
          Expanded(
            child: uiState.foodsData.when(
              data: (items) => ListView(...),
              loading: () => const CircularProgressIndicator(),
              error: (err, stack) => Text(err is AppException ? err.code.localize(context) : 'Error'),
            ),
          ),

          // 3. DRAFT SUBMISSION ACTION
          ElevatedButton(
            onPressed: () async {
              if (_form.valid) {
                // Snapshot the form parameters on click and pass them over the boundary
                final result = await controller.submitNewPlate(
                  name: _form.value['name'] as String,
                  priceLkr: _form.value['price'] as double,
                );
                
                if (result is Success) _form.reset();
              }
            },
            child: const Text('Save Plate'),
          )
        ],
      ),
    );
  }
}
```
