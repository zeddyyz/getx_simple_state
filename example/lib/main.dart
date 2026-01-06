import 'package:flutter/material.dart';
import 'package:getx_simple_state/getx_simple_state.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GetX Simple State Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GetX Simple State Examples'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildExampleCard(
            context,
            'Simple Counter (Obx)',
            'Basic reactive variables with Obx widget',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SimpleCounterPage()),
            ),
          ),
          const SizedBox(height: 12),
          _buildExampleCard(
            context,
            'GetBuilder Example',
            'Manual state updates with update() method',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const GetBuilderPage()),
            ),
          ),
          const SizedBox(height: 12),
          _buildExampleCard(
            context,
            'GetX Widget Example',
            'Reactive controller with GetX widget',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const GetXWidgetPage()),
            ),
          ),
          const SizedBox(height: 12),
          _buildExampleCard(
            context,
            'Workers Example',
            'ever, once, debounce, interval workers',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const WorkersPage()),
            ),
          ),
          const SizedBox(height: 12),
          _buildExampleCard(
            context,
            'StateMixin Example',
            'Async loading/success/error states',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const StateMixinPage()),
            ),
          ),
          const SizedBox(height: 12),
          _buildExampleCard(
            context,
            'Collections Example',
            'RxList, RxMap, RxSet reactive collections',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CollectionsPage()),
            ),
          ),
          const SizedBox(height: 12),
          _buildExampleCard(
            context,
            'Todo List',
            'Complete example with all features',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TodoPage()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExampleCard(
    BuildContext context,
    String title,
    String description,
    VoidCallback onTap,
  ) {
    return Card(
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}

// =============================================================================
// Example 1: Simple Counter with Obx
// =============================================================================

class SimpleCounterPage extends StatelessWidget {
  const SimpleCounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Create reactive variables directly in the widget
    final count = 0.obs;
    final message = 'Tap the button to increment!'.obs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Counter (Obx)'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Obx automatically rebuilds when count changes
            Obx(() => Text(
              'Count: ${count.value}',
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            )),
            const SizedBox(height: 16),
            Obx(() => Text(
              message.value,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            )),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton(
                  heroTag: 'dec',
                  onPressed: () {
                    count.value--;
                    message.value = count.value < 0 ? 'Going negative!' : 'Keep going!';
                  },
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 24),
                FloatingActionButton(
                  heroTag: 'inc',
                  onPressed: () {
                    count.value++;
                    message.value = count.value > 10 
                      ? 'Wow, that\'s a lot!' 
                      : 'Keep going!';
                  },
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Example 2: GetBuilder with manual updates
// =============================================================================

class GetBuilderController extends GetxController {
  int count = 0;

  void increment() {
    count++;
    update(); // Manually trigger rebuild
  }

  void decrement() {
    count--;
    update();
  }

  void incrementById(String id) {
    count++;
    update([id]); // Only update widgets with this ID
  }
}

class GetBuilderPage extends StatelessWidget {
  const GetBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Register controller
    Get.put(GetBuilderController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('GetBuilder Example'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // GetBuilder rebuilds only when update() is called
            GetBuilder<GetBuilderController>(
              builder: (controller) => Text(
                'Count: ${controller.count}',
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            // This widget only updates when update(['display']) is called
            GetBuilder<GetBuilderController>(
              id: 'display',
              builder: (controller) => Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue.withOpacity(0.1),
                child: Text('Display ID: ${controller.count}'),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => Get.find<GetBuilderController>().decrement(),
                  child: const Text('Decrement'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => Get.find<GetBuilderController>().increment(),
                  child: const Text('Increment'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Get.find<GetBuilderController>().incrementById('display'),
              child: const Text('Increment (Display ID only)'),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Example 3: GetX Widget with reactive controller
// =============================================================================

class GetXController extends GetxController {
  final count = 0.obs;
  final name = 'GetX'.obs;

  void increment() => count.value++;
  void decrement() => count.value--;
  
  @override
  void onInit() {
    super.onInit();
    debugPrint('GetXController initialized');
  }

  @override
  void onReady() {
    super.onReady();
    debugPrint('GetXController ready');
  }

  @override
  void onClose() {
    debugPrint('GetXController closed');
    super.onClose();
  }
}

class GetXWidgetPage extends StatelessWidget {
  const GetXWidgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GetX Widget Example'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        // GetX widget provides controller and auto-updates on reactive changes
        child: GetX<GetXController>(
          init: GetXController(),
          builder: (controller) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Hello, ${controller.name.value}!',
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 16),
              Text(
                'Count: ${controller.count.value}',
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FloatingActionButton(
                    heroTag: 'getx_dec',
                    onPressed: controller.decrement,
                    child: const Icon(Icons.remove),
                  ),
                  const SizedBox(width: 24),
                  FloatingActionButton(
                    heroTag: 'getx_inc',
                    onPressed: controller.increment,
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Example 4: Workers (ever, once, debounce, interval)
// =============================================================================

class WorkersController extends GetxController {
  final searchQuery = ''.obs;
  final count = 0.obs;
  final logs = <String>[].obs;

  Worker? _everWorker;
  Worker? _onceWorker;
  Worker? _debounceWorker;
  Worker? _intervalWorker;

  @override
  void onInit() {
    super.onInit();

    // ever: Called every time the value changes
    _everWorker = ever(count, (value) {
      _addLog('ever: count changed to $value');
    });

    // once: Called only the first time the value changes
    _onceWorker = once(count, (value) {
      _addLog('once: count first changed to $value');
    });

    // debounce: Called after user stops typing for 500ms
    _debounceWorker = debounce(
      searchQuery,
      (value) {
        if (value.isNotEmpty) {
          _addLog('debounce: searching for "$value"');
        }
      },
      time: const Duration(milliseconds: 500),
    );

    // interval: Called at most once per second
    _intervalWorker = interval(
      count,
      (value) {
        _addLog('interval: count is $value');
      },
      time: const Duration(seconds: 1),
    );
  }

  void _addLog(String message) {
    final time = DateTime.now().toString().substring(11, 19);
    logs.insert(0, '[$time] $message');
    if (logs.length > 20) logs.removeLast();
  }

  void increment() => count.value++;

  void clearLogs() => logs.clear();

  @override
  void onClose() {
    _everWorker?.dispose();
    _onceWorker?.dispose();
    _debounceWorker?.dispose();
    _intervalWorker?.dispose();
    super.onClose();
  }
}

class WorkersPage extends StatelessWidget {
  const WorkersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(WorkersController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workers Example'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: controller.clearLogs,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search field with debounce
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search (debounced)',
                    hintText: 'Type to see debounce in action',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => controller.searchQuery.value = value,
                ),
                const SizedBox(height: 16),
                // Counter with ever/once/interval
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Obx(() => Text(
                      'Count: ${controller.count.value}',
                      style: const TextStyle(fontSize: 24),
                    )),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: controller.increment,
                      child: const Text('Increment'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Logs:', style: TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                Obx(() => Text('${controller.logs.length} entries')),
              ],
            ),
          ),
          Expanded(
            child: Obx(() => ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.logs.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  controller.logs[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: Colors.grey[700],
                  ),
                ),
              ),
            )),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Example 5: StateMixin for async operations
// =============================================================================

class User {
  final String name;
  final String email;

  User({required this.name, required this.email});
}

class StateMixinController extends GetxController with StateMixin<User> {
  @override
  void onInit() {
    super.onInit();
    fetchUser();
  }

  Future<void> fetchUser() async {
    await futurize(() async {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      
      // Randomly return success, error, or empty
      final random = DateTime.now().millisecond % 3;
      if (random == 0) {
        throw Exception('Network error');
      } else if (random == 1) {
        return null; // Empty
      }
      
      return User(name: 'John Doe', email: 'john@example.com');
    });
  }
}

class StateMixinPage extends StatelessWidget {
  const StateMixinPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StateMixinController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('StateMixin Example'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(() => controller.obx<Widget>(
              (user) => Column(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 64),
                  const SizedBox(height: 16),
                  Text('Welcome, ${user.name}!', style: const TextStyle(fontSize: 24)),
                  Text(user.email, style: TextStyle(color: Colors.grey[600])),
                ],
              ),
              onLoading: () => const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading user...'),
                ],
              ),
              onError: (error) => Column(
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 64),
                  const SizedBox(height: 16),
                  Text('Error: $error', style: const TextStyle(color: Colors.red)),
                ],
              ),
              onEmpty: () => const Column(
                children: [
                  Icon(Icons.inbox, color: Colors.grey, size: 64),
                  SizedBox(height: 16),
                  Text('No user found'),
                ],
              ),
            )),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: controller.fetchUser,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Example 6: Collections (RxList, RxMap, RxSet)
// =============================================================================

class CollectionsController extends GetxController {
  final list = <String>[].obs;
  final map = <String, int>{}.obs;
  final set = <String>{}.obs;

  void addToList(String item) => list.add(item);
  void removeFromList(int index) => list.removeAt(index);
  
  void addToMap(String key, int value) => map[key] = value;
  void removeFromMap(String key) => map.remove(key);
  
  void addToSet(String item) => set.add(item);
  void removeFromSet(String item) => set.remove(item);
}

class CollectionsPage extends StatelessWidget {
  const CollectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CollectionsController());

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Collections Example'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'RxList'),
              Tab(text: 'RxMap'),
              Tab(text: 'RxSet'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // RxList tab
            _buildListTab(controller),
            // RxMap tab
            _buildMapTab(controller),
            // RxSet tab
            _buildSetTab(controller),
          ],
        ),
      ),
    );
  }

  Widget _buildListTab(CollectionsController controller) {
    final textController = TextEditingController();
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: textController,
                  decoration: const InputDecoration(
                    labelText: 'Add item',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  if (textController.text.isNotEmpty) {
                    controller.addToList(textController.text);
                    textController.clear();
                  }
                },
                child: const Text('Add'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() => ListView.builder(
            itemCount: controller.list.length,
            itemBuilder: (context, index) => ListTile(
              title: Text(controller.list[index]),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => controller.removeFromList(index),
              ),
            ),
          )),
        ),
      ],
    );
  }

  Widget _buildMapTab(CollectionsController controller) {
    final keyController = TextEditingController();
    final valueController = TextEditingController();
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: keyController,
                  decoration: const InputDecoration(
                    labelText: 'Key',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: valueController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Value',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  final key = keyController.text;
                  final value = int.tryParse(valueController.text) ?? 0;
                  if (key.isNotEmpty) {
                    controller.addToMap(key, value);
                    keyController.clear();
                    valueController.clear();
                  }
                },
                child: const Text('Add'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() => ListView(
            children: controller.map.entries.map((entry) => ListTile(
              title: Text('${entry.key}: ${entry.value}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => controller.removeFromMap(entry.key),
              ),
            )).toList(),
          )),
        ),
      ],
    );
  }

  Widget _buildSetTab(CollectionsController controller) {
    final textController = TextEditingController();
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: textController,
                  decoration: const InputDecoration(
                    labelText: 'Add unique item',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  if (textController.text.isNotEmpty) {
                    controller.addToSet(textController.text);
                    textController.clear();
                  }
                },
                child: const Text('Add'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() => ListView(
            children: controller.set.mapElements((item) => ListTile(
              title: Text(item),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => controller.removeFromSet(item),
              ),
            )).toList(),
          )),
        ),
      ],
    );
  }
}

// =============================================================================
// Example 7: Complete Todo App
// =============================================================================

class TodoItem {
  final String id;
  final String title;
  final bool isCompleted;

  TodoItem({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  TodoItem copyWith({String? id, String? title, bool? isCompleted}) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class TodoController extends GetxController {
  final todos = <TodoItem>[].obs;
  final filter = 'all'.obs;

  void addTodo(String title) {
    if (title.trim().isEmpty) return;
    
    todos.add(TodoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
    ));
  }

  void toggleTodo(String id) {
    final index = todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      todos[index] = todos[index].copyWith(isCompleted: !todos[index].isCompleted);
      todos.refresh();
    }
  }

  void removeTodo(String id) {
    todos.removeWhere((t) => t.id == id);
  }

  List<TodoItem> get filteredTodos {
    switch (filter.value) {
      case 'completed':
        return todos.where((t) => t.isCompleted).toList();
      case 'pending':
        return todos.where((t) => !t.isCompleted).toList();
      default:
        return todos.toList();
    }
  }

  int get completedCount => todos.where((t) => t.isCompleted).length;
  int get pendingCount => todos.where((t) => !t.isCompleted).length;
}

class TodoPage extends StatelessWidget {
  const TodoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TodoController());
    final textController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: textController,
                    decoration: const InputDecoration(
                      hintText: 'Add a new todo...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (value) {
                      controller.addTodo(value);
                      textController.clear();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    controller.addTodo(textController.text);
                    textController.clear();
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(() => Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: controller.filter.value == 'all',
                  onSelected: (_) => controller.filter.value = 'all',
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Pending'),
                  selected: controller.filter.value == 'pending',
                  onSelected: (_) => controller.filter.value = 'pending',
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Completed'),
                  selected: controller.filter.value == 'completed',
                  onSelected: (_) => controller.filter.value = 'completed',
                ),
                const Spacer(),
                Text(
                  '${controller.completedCount}/${controller.todos.length}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            )),
          ),
          const Divider(),
          Expanded(
            child: Obx(() {
              final items = controller.filteredTodos;
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    controller.todos.isEmpty
                        ? 'No todos yet. Add one above!'
                        : 'No todos match the current filter.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                );
              }
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final todo = items[index];
                  return Dismissible(
                    key: Key(todo.id),
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => controller.removeTodo(todo.id),
                    child: ListTile(
                      leading: Checkbox(
                        value: todo.isCompleted,
                        onChanged: (_) => controller.toggleTodo(todo.id),
                      ),
                      title: Text(
                        todo.title,
                        style: TextStyle(
                          decoration: todo.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: todo.isCompleted ? Colors.grey : null,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

