# Codebase Refactoring Guide

This guide explains the refactoring changes made to improve code quality, maintainability, and follow GetX best practices.

## 🎯 Goals

1. **Centralized Dependency Injection** - All controllers registered in one place
2. **Proper Error Handling** - Consistent error handling across the app
3. **Centralized Storage** - Type-safe local storage management
4. **Modular Architecture** - Separation of concerns
5. **WORA Principles** - Write Once, Run Anywhere

## 📁 New Structure

```
lib/
├── core/
│   ├── base/              # Base classes
│   │   └── base_controller.dart
│   ├── di/                # Dependency Injection
│   │   └── app_bindings.dart
│   ├── errors/            # Error handling
│   │   ├── app_exceptions.dart
│   │   └── error_handler.dart
│   ├── storage/            # Local storage
│   │   └── storage_service.dart
│   ├── services/          # Core services
│   └── widgets/           # Reusable widgets
├── features/              # Feature modules
│   ├── controllers/       # GetX controllers
│   ├── data/              # Models and repositories
│   └── presentation/      # UI (pages, widgets)
└── main.dart
```

## 🔧 Key Changes

### 1. Dependency Injection (GetX Bindings)

**Before:**
```dart
// Controllers initialized everywhere
UserController userController = Get.put(UserController());
CartController cartController = Get.put(CartController());
```

**After:**
```dart
// All controllers registered in app_bindings.dart
class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserController>(() => UserController(), fenix: true);
    Get.lazyPut<CartController>(() => CartController(), fenix: true);
  }
}

// Use Get.find() in widgets
final userController = Get.find<UserController>();
```

### 2. Storage Service

**Before:**
```dart
SharedPreferences prefs = await SharedPreferences.getInstance();
String? token = prefs.getString('token');
```

**After:**
```dart
final storage = StorageService.instance;
String? token = storage.getToken();
// or
String? token = storage.getString('token');
```

### 3. Error Handling

**Before:**
```dart
try {
  // operation
} catch (e) {
  print(e);
  ErrorSnackbar.show(context, e.toString());
}
```

**After:**
```dart
// In BaseController
await executeWithLoading(() async {
  // operation
  return result;
}, showErrorSnackbar: true);
```

### 4. BaseController Improvements

All controllers extending `BaseController` now have:
- Automatic error handling
- Loading state management
- Error snackbar display
- Success messages

## 📝 Migration Steps

### Step 1: Update Controller Initialization

Replace `Get.put()` with `Get.find()`:

```dart
// ❌ Old way
final controller = Get.put(MyController());

// ✅ New way
final controller = Get.find<MyController>();
```

### Step 2: Use StorageService

Replace direct SharedPreferences access:

```dart
// ❌ Old way
SharedPreferences prefs = await SharedPreferences.getInstance();
await prefs.setString('token', token);
String? token = prefs.getString('token');

// ✅ New way
final storage = StorageService.instance;
await storage.setToken(token);
String? token = storage.getToken();
```

### Step 3: Use BaseController Methods

For controllers extending `BaseController`:

```dart
// ❌ Old way
try {
  setLoading(true);
  final result = await someOperation();
  setLoading(false);
} catch (e) {
  setLoading(false);
  ErrorSnackbar.show(context, e.toString());
}

// ✅ New way
await executeWithLoading(() async {
  return await someOperation();
}, showErrorSnackbar: true);
```

### Step 4: Handle Errors Properly

```dart
// Errors are automatically handled by BaseController
// But you can also catch specific exceptions:

try {
  await operation();
} on AuthenticationException catch (e) {
  // Handle auth errors specifically
  navigateToLogin();
} on NetworkException catch (e) {
  // Handle network errors
  showOfflineMessage();
}
```

## 🚀 Best Practices

### 1. Controller Registration

- Register all controllers in `app_bindings.dart`
- Use `lazyPut` for most controllers (loaded when first accessed)
- Use `permanent: true` for controllers that should persist
- Use `fenix: true` to allow controllers to be recreated after disposal

### 2. Storage Access

- Always use `StorageService.instance` instead of direct SharedPreferences
- Use convenience methods when available (`getToken()`, `setToken()`, etc.)
- Storage service is initialized in `main()` - no need to initialize again

### 3. Error Handling

- Let `BaseController.executeWithLoading()` handle errors automatically
- Use custom exceptions for specific error types
- Show user-friendly error messages

### 4. Code Organization

- Keep controllers focused on business logic
- Delegate all network/data access to repositories
- Keep UI logic in presentation layer
- Use mixins for reusable functionality

## 🗂 Repository Layer

- `ApiRepository` defines the contract for remote calls
- `ApiRepositoryImpl` delegates to `ApiClient` and lives in `features/data/repositories`
- `BaseController` now exposes `apiRepository`, so every controller can call `apiRepository.get(...)`
- Bind `ApiRepository` in `AppBindings` to keep dependency injection consistent
- When adding feature-specific repositories, inject `ApiRepository` there and expose higher-level methods to controllers

## 📚 Examples

### Example 1: Simple Controller

```dart
class MyController extends BaseController {
  Future<void> fetchData() async {
    await executeWithLoading(() async {
      final response = await apiRepository.authGet('/data');
      // Process response
      return response;
    });
  }
}
```

### Example 2: Using Storage

```dart
class AuthController extends BaseController {
  final _storage = StorageService.instance;
  
  Future<void> login(String email, String password) async {
    await executeWithLoading(() async {
      // Login logic
      final token = 'received_token';
      await _storage.setToken(token);
      await _storage.setUserEmail(email);
      return true;
    }, successMessage: 'Login successful');
  }
  
  bool get isLoggedIn => _storage.isLoggedIn;
}
```

### Example 3: Error Handling

```dart
class DataController extends BaseController {
  Future<void> loadData() async {
    await executeWithLoading(() async {
      // This will automatically:
      // 1. Set loading state
      // 2. Clear previous errors
      // 3. Handle any exceptions
      // 4. Show error snackbar if error occurs
      return await fetchData();
    }, showErrorSnackbar: true);
  }
}
```

## ⚠️ Important Notes

1. **Don't use `Get.put()` in widgets** - Use `Get.find()` instead
2. **Don't access SharedPreferences directly** - Use `StorageService`
3. **Extend BaseController** - For automatic error handling
4. **Register new controllers** - Add them to `app_bindings.dart`

## 🔄 Next Steps (Future Improvements)

1. **Use Cases** - Business logic layer
2. **Data Sources** - Remote and local data sources
3. **Testing** - Unit and integration tests

## 📖 Resources

- [GetX Documentation](https://pub.dev/packages/get)
- [GetX Bindings](https://github.com/jonataslaw/getx#dependency-injection)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

