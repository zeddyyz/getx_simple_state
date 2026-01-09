# GetX Simple State

A lightweight and powerful state management solution extracted from GetX, focusing only on reactive state management with dependency injection support.

## Features

- 🚀 **Reactive Variables**: Make any variable reactive with `.obs`
- 🔄 **Automatic UI Updates**: Widgets automatically rebuild when reactive variables change
- 🎯 **Controllers**: `GetxController` and `GetxService` for organized state management
- 💉 **Dependency Injection**: `Get.put()`, `Get.find()`, `Get.delete()` for DI
- ⚡ **Workers**: `ever()`, `once()`, `debounce()`, `interval()` for reactive side-effects
- 📊 **StateMixin**: Handle async loading/success/error states easily
- 🧱 **Multiple Widgets**: `Obx`, `GetX`, `GetBuilder` for different use cases
- 📦 **Minimal Dependencies**: Only depends on Flutter SDK
- ⚡ **High Performance**: Optimized for minimal overhead and maximum performance

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  getx_simple_state: ^1.0.0
```

## Quick Start

### 1. Basic Reactive Variables with Obx

```dart
import 'package:flutter/material.dart';
import 'package:getx_simple_state/getx_simple_state.dart';

class CounterApp extends StatelessWidget {
  // Create reactive variables
  final count = 0.obs;
  final message = 'Hello World'.obs;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('GetX Simple State')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Reactive widgets automatically rebuild
              Obx(() => Text('Count: ${count.value}')),
              Obx(() => Text(message.value)),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  count.value++; // This will trigger UI update
                  if (count.value > 5) {
                    message.value = 'Count is getting high!';
                  }
                },
                child: Text('Increment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### 2. Using Controllers with GetX Widget (Reactive)

```dart
class CounterController extends GetxController {
  final count = 0.obs;
  final isLoading = false.obs;

  void increment() => count.value++;
  void decrement() => count.value--;

  Future<void> reset() async {
    isLoading.value = true;
    await Future.delayed(Duration(seconds: 1));
    count.value = 0;
    isLoading.value = false;
  }

  @override
  void onInit() {
    super.onInit();
    print('Counter controller initialized');
  }

  @override
  void onReady() {
    super.onReady();
    print('Counter controller ready (after first frame)');
  }

  @override
  void onClose() {
    print('Counter controller disposed');
    super.onClose();
  }
}

class CounterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Counter with GetX')),
      body: Center(
        // GetX widget provides controller and auto-updates on .obs changes
        child: GetX<CounterController>(
          init: CounterController(),
          builder: (controller) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              controller.isLoading.value
                  ? CircularProgressIndicator()
                  : Text('Count: ${controller.count.value}',
                      style: TextStyle(fontSize: 24)),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(onPressed: controller.decrement, child: Text('-')),
                  ElevatedButton(onPressed: controller.increment, child: Text('+')),
                  ElevatedButton(onPressed: controller.reset, child: Text('Reset')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### 3. Using GetBuilder (Manual Updates)

```dart
class ManualController extends GetxController {
  int count = 0; // Not reactive - uses update() instead

  void increment() {
    count++;
    update(); // Manually trigger rebuild
  }

  void incrementById() {
    count++;
    update(['counter']); // Only update widgets with id 'counter'
  }
}

class ManualCounterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Rebuilds when update() is called
          GetBuilder<ManualController>(
            init: ManualController(),
            builder: (controller) => Text('Count: ${controller.count}'),
          ),
          // Only rebuilds when update(['counter']) is called
          GetBuilder<ManualController>(
            id: 'counter',
            builder: (controller) => Text('ID Counter: ${controller.count}'),
          ),
        ],
      ),
    );
  }
}
```

### 4. Dependency Injection

```dart
void main() {
  // Register controllers
  Get.put(CounterController());
  Get.put(UserController(), tag: 'admin');

  // Lazy registration (created when first accessed)
  Get.lazyPut(() => HeavyController());

  // Async registration
  Get.putAsync(() async {
    final service = ApiService();
    await service.init();
    return service;
  });

  runApp(MyApp());
}

class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Find registered controllers
    final counter = Get.find<CounterController>();
    final admin = Get.find<UserController>(tag: 'admin');

    return Text('Count: ${counter.count.value}');
  }
}

// Delete when done
Get.delete<CounterController>();
```

### 5. Workers (Reactive Side Effects)

```dart
class SearchController extends GetxController {
  final query = ''.obs;
  final results = <String>[].obs;

  @override
  void onInit() {
    super.onInit();

    // Called every time query changes
    ever(query, (value) => print('Query: $value'));

    // Called only the first time query changes
    once(query, (value) => print('First search: $value'));

    // Called after user stops typing for 500ms
    debounce(query, (value) => search(value),
      time: Duration(milliseconds: 500));

    // Called at most once per second
    interval(query, (value) => logAnalytics(value),
      time: Duration(seconds: 1));
  }

  void search(String value) async {
    results.value = await api.search(value);
  }
}
```

### 6. StateMixin for Async Operations

```dart
class UserController extends GetxController with StateMixin<User> {
  @override
  void onInit() {
    super.onInit();
    fetchUser();
  }

  Future<void> fetchUser() async {
    // Automatically manages loading/success/error states
    await futurize(() => api.getUser());
  }

  // Or manually control states:
  Future<void> fetchUserManual() async {
    setLoading();
    try {
      final user = await api.getUser();
      if (user == null) {
        setEmpty();
      } else {
        setSuccess(user);
      }
    } catch (e) {
      setError(e.toString());
    }
  }
}

class UserPage extends StatelessWidget {
  final controller = Get.put(UserController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => controller.obx(
      (user) => Text('Hello, ${user.name}!'),
      onLoading: () => CircularProgressIndicator(),
      onError: (error) => Text('Error: $error'),
      onEmpty: () => Text('No user found'),
    ));
  }
}
```

### 7. Reactive Collections

```dart
class TodoController extends GetxController {
  final todos = <String>[].obs;      // RxList
  final settings = <String, bool>{}.obs;  // RxMap
  final tags = <String>{}.obs;       // RxSet

  void addTodo(String todo) => todos.add(todo);
  void removeTodo(int index) => todos.removeAt(index);

  void toggleSetting(String key) {
    settings[key] = !(settings[key] ?? false);
  }

  void addTag(String tag) => tags.add(tag);
}
```

### 8. GetxService (Persistent Services)

```dart
// Services are never auto-removed
class AuthService extends GetxService {
  final isLoggedIn = false.obs;
  final user = Rxn<User>();

  Future<AuthService> init() async {
    // Check stored credentials
    final token = await storage.getToken();
    if (token != null) {
      isLoggedIn.value = true;
      user.value = await api.getUser(token);
    }
    return this;
  }
}

void main() async {
  // Initialize service before app starts
  await Get.putAsync(() => AuthService().init());
  runApp(MyApp());
}
```

### 9. ControllerRegistrationListener

Wait for async controller registration:

```dart
// Useful when controller is registered asynchronously
ControllerRegistrationListener<MyController>(
  loadingWidget: CircularProgressIndicator(),
  timeout: Duration(seconds: 5),
  onTimeout: () => print('Controller not found!'),
  isAutoReactive: true, // Use GetX (true) or GetBuilder (false)
  builder: (controller) => Text('Value: ${controller.value}'),
)
```

## API Reference

### Reactive Types

| Type                     | Description                   |
| ------------------------ | ----------------------------- |
| `Rx<T>`                  | Reactive wrapper for any type |
| `Rxn<T>`                 | Nullable reactive wrapper     |
| `RxInt` / `RxnInt`       | Reactive int                  |
| `RxDouble` / `RxnDouble` | Reactive double               |
| `RxString` / `RxnString` | Reactive String               |
| `RxBool` / `RxnBool`     | Reactive bool                 |
| `RxList<E>`              | Reactive List                 |
| `RxMap<K,V>`             | Reactive Map                  |
| `RxSet<E>`               | Reactive Set                  |

### Extensions

```dart
final name = 'John'.obs;        // RxString
final age = 25.obs;             // RxInt
final height = 5.9.obs;         // RxDouble
final isActive = true.obs;      // RxBool
final items = [1, 2, 3].obs;    // RxList<int>
final map = {'a': 1}.obs;       // RxMap<String, int>
final set = {'a', 'b'}.obs;     // RxSet<String>
final user = User().obs;        // Rx<User>
```

### Widgets

| Widget                                  | Description                      |
| --------------------------------------- | -------------------------------- |
| `Obx(() => Widget)`                     | Auto-subscribing reactive widget |
| `ObxValue<T>(builder, data)`            | Reactive widget with local state |
| `GetX<T>(builder: (c) => Widget)`       | Controller-bound reactive widget |
| `GetBuilder<T>(builder: (c) => Widget)` | Manual update widget             |
| `GetView<T>(builder: (c) => Widget)`    | Simple controller access         |
| `ControllerRegistrationListener<T>`     | Waits for async registration     |

### Controllers

| Class            | Description                                   |
| ---------------- | --------------------------------------------- |
| `GetxController` | Base controller with lifecycle and `update()` |
| `GetxService`    | Persistent service (never auto-removed)       |

### Dependency Injection

```dart
Get.put<T>(instance)           // Register instance
Get.putAsync<T>(() async => T) // Register with async init
Get.lazyPut<T>(() => T)        // Lazy registration
Get.find<T>()                  // Find registered instance
Get.isRegistered<T>()          // Check if registered
Get.delete<T>()                // Delete instance
Get.deleteAll()                // Delete all instances
```

### Workers

```dart
ever(rx, callback)      // Called on every change
once(rx, callback)      // Called only first time
debounce(rx, callback)  // Called after changes stop
interval(rx, callback)  // Called at intervals
everAll([rx1, rx2], callback)  // Listen to multiple
```

### Lifecycle Methods

```dart
class MyController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    // Called when controller is created
  }

  @override
  void onReady() {
    super.onReady();
    // Called after first frame is rendered
  }

  @override
  void onClose() {
    // Called when controller is disposed
    super.onClose();
  }
}
```

## Migration from GetX

If you're migrating from GetX and only need state management:

| GetX                     | GetX Simple State           |
| ------------------------ | --------------------------- |
| `GetxController`         | `GetxController` ✅         |
| `GetxService`            | `GetxService` ✅            |
| `Get.put()`              | `Get.put()` ✅              |
| `Get.find()`             | `Get.find()` ✅             |
| `Obx()`                  | `Obx()` ✅                  |
| `GetX<T>()`              | `GetX<T>()` ✅              |
| `GetBuilder<T>()`        | `GetBuilder<T>()` ✅        |
| `ever()`, `once()`, etc. | `ever()`, `once()`, etc. ✅ |
| `Get.to()`, routing      | ❌ Not included             |
| `GetConnect`             | ❌ Not included             |
| Internationalization     | ❌ Not included             |

## Performance Tips

1. **Use Obx sparingly**: Wrap only the widgets that need to be reactive
2. **Avoid nested Obx**: Each Obx should contain minimal widget tree
3. **Use GetBuilder for non-reactive**: When you don't need `.obs`, use `GetBuilder` with `update()`
4. **Use ID-based updates**: `update(['id'])` to update only specific widgets
5. **Dispose properly**: Use `autoRemove: true` or manually call `Get.delete()`

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

This package is based on the excellent state management system from [GetX](https://pub.dev/packages/get) by Jonny Borges. We've extracted and enhanced the core reactive state management features to create a focused, lightweight alternative.
