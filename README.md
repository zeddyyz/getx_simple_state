# GetX Simple State

A lightweight and simple state management solution extracted from GetX, focusing only on reactive state management without the additional complexity of routing, dependency injection, and other features.

## Features

- 🚀 **Reactive Variables**: Make any variable reactive with `.obs`
- 🔄 **Automatic UI Updates**: Widgets automatically rebuild when reactive variables change
- 🎯 **Simple Controllers**: Organize your state with lightweight controllers
- 📦 **Minimal Dependencies**: Only depends on Flutter SDK
- ⚡ **High Performance**: Optimized for minimal overhead and maximum performance

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  getx_simple_state: ^1.0.0
```

## Quick Start

### 1. Basic Reactive Variables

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

### 2. Using Controllers

```dart
class CounterController extends SimpleController {
  final count = 0.obs;
  final isLoading = false.obs;

  void increment() {
    count.value++;
  }

  void decrement() {
    count.value--;
  }

  Future<void> reset() async {
    isLoading.value = true;
    await Future.delayed(Duration(seconds: 1)); // Simulate async operation
    count.value = 0;
    isLoading.value = false;
  }

  @override
  void onInit() {
    super.onInit();
    print('Counter controller initialized');
  }

  @override
  void onClose() {
    print('Counter controller disposed');
    super.onClose();
  }
}

class CounterPage extends StatelessWidget {
  final controller = CounterController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Counter with Controller')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(() => controller.isLoading.value
                ? CircularProgressIndicator()
                : Text('Count: ${controller.count.value}',
                    style: TextStyle(fontSize: 24))),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: controller.decrement,
                  child: Text('-'),
                ),
                ElevatedButton(
                  onPressed: controller.increment,
                  child: Text('+'),
                ),
                ElevatedButton(
                  onPressed: controller.reset,
                  child: Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

### 3. Reactive Collections

```dart
class TodoController extends SimpleController {
  final todos = <String>[].obs;
  final filter = 'all'.obs; // 'all', 'completed', 'pending'

  void addTodo(String todo) {
    todos.add(todo);
  }

  void removeTodo(int index) {
    todos.removeAt(index);
  }

  void setFilter(String newFilter) {
    filter.value = newFilter;
  }
}

class TodoPage extends StatelessWidget {
  final controller = TodoController();
  final textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Todo List')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: textController,
                    decoration: InputDecoration(hintText: 'Add todo'),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (textController.text.isNotEmpty) {
                      controller.addTodo(textController.text);
                      textController.clear();
                    }
                  },
                  child: Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() => ListView.builder(
              itemCount: controller.todos.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(controller.todos[index]),
                  trailing: IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () => controller.removeTodo(index),
                  ),
                );
              },
            )),
          ),
        ],
      ),
    );
  }
}
```

## API Reference

### Reactive Types

- `RxString` - Reactive String
- `RxInt` - Reactive int
- `RxDouble` - Reactive double
- `RxBool` - Reactive bool
- `RxList<T>` - Reactive List
- `Rx<T>` - Reactive wrapper for any type

### Extensions

```dart
// Make any value reactive
final name = 'John'.obs;        // RxString
final age = 25.obs;             // RxInt
final height = 5.9.obs;         // RxDouble
final isActive = true.obs;      // RxBool
final items = [1, 2, 3].obs;    // RxList<int>
final user = User().obs;        // Rx<User>
```

### Widgets

- `Obx(() => Widget)` - Reactive widget that rebuilds when observables change
- `ObxValue<T>(builder, initialData)` - Reactive widget with local state

### Controllers

- `SimpleController` - Base controller with lifecycle methods
- `RxController` - Lightweight controller for reactive variables only

### Lifecycle Methods

```dart
class MyController extends SimpleController {
  @override
  void onInit() {
    // Called when controller is created
    super.onInit();
  }

  @override
  void onReady() {
    // Called when controller is ready
  }

  @override
  void onClose() {
    // Called when controller is disposed
    super.onClose();
  }
}
```

## Performance Tips

1. **Use Obx sparingly**: Wrap only the widgets that need to be reactive
2. **Avoid nested Obx**: Each Obx should contain minimal widget tree
3. **Use controllers**: Organize related state in controllers for better performance
4. **Dispose properly**: Controllers automatically dispose reactive variables

## Migration from GetX

If you're migrating from GetX and only need state management:

1. Replace `GetxController` with `SimpleController`
2. Replace `GetX<Controller>` widgets with `Obx`
3. Remove dependency injection code (use regular Dart constructors)
4. Remove routing code (use regular Flutter navigation)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

This package is based on the excellent state management system from [GetX](https://github.com/jonataslaw/getx) by Jonny Borges. We've extracted and simplified the core reactive state management features to create a lightweight alternative.
