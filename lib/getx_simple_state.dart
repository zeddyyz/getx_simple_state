/// GetX Simple State - A lightweight state management solution
///
/// This library provides reactive state management capabilities extracted from GetX,
/// focusing only on the core state management features without the additional
/// complexity of routing and other features.
///
/// ## Features
///
/// - **Reactive Variables**: Use `.obs` to make any variable reactive
/// - **Reactive Widgets**: Use `Obx()`, `GetX()`, and `GetBuilder()` widgets
/// - **Controllers**: Extend `GetxController` or `GetxService` for organized state management
/// - **Dependency Injection**: Use `Get.put()`, `Get.find()`, `Get.delete()` for DI
/// - **Workers**: Use `ever()`, `once()`, `interval()`, `debounce()` for reactive side-effects
/// - **StateMixin**: Handle async loading/success/error states easily
/// - **Lightweight**: Minimal dependencies and overhead
///
/// ## Basic Usage
///
/// ```dart
/// // Create reactive variables
/// final count = 0.obs;
/// final name = 'Flutter'.obs;
///
/// // Use in widgets
/// Obx(() => Text('Count: ${count.value}'))
///
/// // Update values
/// count.value++;
/// name.value = 'GetX Simple State';
/// ```
///
/// ## Controllers
///
/// ```dart
/// class CounterController extends GetxController {
///   final count = 0.obs;
///
///   void increment() => count.value++;
///   void decrement() => count.value--;
/// }
///
/// // Register controller
/// Get.put(CounterController());
///
/// // Use in widget
/// GetX<CounterController>(
///   builder: (controller) => Text('Count: ${controller.count.value}'),
/// )
/// ```
///
/// ## GetBuilder (Simple State)
///
/// ```dart
/// class CounterController extends GetxController {
///   int count = 0;
///
///   void increment() {
///     count++;
///     update(); // Manually trigger rebuild
///   }
/// }
///
/// GetBuilder<CounterController>(
///   init: CounterController(),
///   builder: (controller) => Text('Count: ${controller.count}'),
/// )
/// ```
///
/// ## Workers
///
/// ```dart
/// class SearchController extends GetxController {
///   final query = ''.obs;
///
///   @override
///   void onInit() {
///     super.onInit();
///     // Debounce search
///     debounce(query, (value) => search(value), time: Duration(milliseconds: 500));
///   }
/// }
/// ```
///
/// ## StateMixin for Async Operations
///
/// ```dart
/// class UserController extends GetxController with StateMixin<User> {
///   Future<void> fetchUser() async {
///     await futurize(() => api.getUser());
///   }
/// }
///
/// // In widget
/// controller.obx(
///   (user) => Text('Hello, ${user.name}!'),
///   onLoading: CircularProgressIndicator(),
///   onError: (error) => Text('Error: $error'),
/// )
/// ```
library getx_simple_state;

export 'src/core/rx_interface.dart';
// Core exports
export 'src/core/typedefs.dart';
// Dependency injection
export 'src/instance/instance_manager.dart';
// Mixins
export 'src/mixins/state_mixin.dart';
export 'src/rx_flutter/controller_registration_listener.dart';
export 'src/rx_flutter/get_builder.dart';
export 'src/rx_flutter/getx_widget.dart';
// Reactive widgets
export 'src/rx_flutter/obx_widget.dart';
export 'src/rx_types/rx_collections.dart';
// Reactive types
export 'src/rx_types/rx_impl.dart';
// Controllers and state management
export 'src/simple/controllers.dart';
export 'src/simple/list_notifier.dart';
export 'src/simple/simple_builder.dart';
// Workers
export 'src/workers/workers.dart';
