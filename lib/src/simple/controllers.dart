import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'list_notifier.dart';

/// A base controller class that provides state management functionality.
///
/// Extend this class to create a controller that can be used with the
/// state management system. This class provides methods to update the UI
/// when the controller's state changes.
///
/// Example:
/// ```dart
/// class CounterController extends GetxController {
///   var count = 0;
///
///   void increment() {
///     count++;
///     update(); // Triggers UI update
///   }
/// }
/// ```
abstract class GetxController extends ListNotifier with GetLifeCycleMixin {
  /// Notifies listeners to update the UI.
  ///
  /// When called without parameters, it will update all widgets that depend on
  /// this controller. You can also specify specific widget IDs to update only
  /// those widgets.
  ///
  /// Parameters:
  /// - [ids]: Optional list of widget IDs to update. If null, updates all widgets.
  /// - [condition]: If false, the update will be skipped.
  ///
  void update([List<Object>? ids, bool condition = true]) {
    if (!condition) {
      return;
    }
    if (ids == null) {
      refresh();
    } else {
      for (final id in ids) {
        refreshGroup(id);
      }
    }
  }
}

/// Backwards compatibility alias for GetxController
@Deprecated('Use GetxController instead')
typedef SimpleController = GetxController;

/// Backwards compatibility alias for GetxController
@Deprecated('Use GetxController instead')
typedef RxController = GetxController;

/// A service class that persists throughout the app's lifecycle.
///
/// Unlike [GetxController], a [GetxService] is not automatically disposed
/// when not in use. It's designed for services that need to persist, such as
/// API clients, authentication services, or database connections.
///
/// Example:
/// ```dart
/// class AuthService extends GetxService {
///   final isLoggedIn = false.obs;
///
///   Future<AuthService> init() async {
///     // Initialize authentication
///     return this;
///   }
///
///   @override
///   void onInit() {
///     super.onInit();
///     // Setup listeners
///   }
/// }
///
/// // Usage:
/// await Get.putAsync(() => AuthService().init());
/// final authService = Get.find<AuthService>();
/// ```
abstract class GetxService extends GetxController {
  /// Services are not auto-removed by default
  @override
  bool get autoRemove => false;
}

/// A mixin that provides scroll-based data fetching capabilities.
///
/// This mixin can be used with controllers that need to load more data
/// when the user scrolls to the top or bottom of a scrollable view.
///
/// Example:
/// ```dart
/// class MyController extends GetxController with ScrollMixin {
///   @override
///   Future<void> onEndScroll() async {
///     // Load more data when scrolled to bottom
///   }
///
///   @override
///   Future<void> onTopScroll() async {
///     // Load previous data when scrolled to top
///   }
/// }
/// ```
mixin ScrollMixin on GetLifeCycleMixin {
  /// The scroll controller used to detect scroll position
  final ScrollController scroll = ScrollController();

  @override
  void onInit() {
    super.onInit();
    scroll.addListener(_listener);
  }

  /// Flag to prevent multiple simultaneous bottom fetches
  bool _canFetchBottom = true;

  /// Flag to prevent multiple simultaneous top fetches
  bool _canFetchTop = true;

  void _listener() {
    if (scroll.position.atEdge) {
      _checkIfCanLoadMore();
    }
  }

  Future<void> _checkIfCanLoadMore() async {
    if (scroll.position.pixels == 0) {
      if (!_canFetchTop) return;
      _canFetchTop = false;
      await onTopScroll();
      _canFetchTop = true;
    } else {
      if (!_canFetchBottom) return;
      _canFetchBottom = false;
      await onEndScroll();
      _canFetchBottom = true;
    }
  }

  /// this method is called when the scroll is at the bottom
  Future<void> onEndScroll();

  /// this method is called when the scroll is at the top
  Future<void> onTopScroll();

  @override
  void onClose() {
    scroll.removeListener(_listener);
    scroll.dispose();
    super.onClose();
  }
}

/// A mixin that provides lifecycle callbacks for controllers.
///
/// This mixin provides standard lifecycle methods that are called at
/// appropriate times during the controller's lifecycle.
///
/// Example:
/// ```dart
/// class MyController extends GetxController {
///   @override
///   void onInit() {
///     super.onInit();
///     // Initialize your controller here
///   }
///
///   @override
///   void onReady() {
///     super.onReady();
///     // Called after the widget is rendered
///   }
///
///   @override
///   void onClose() {
///     // Clean up resources here
///     super.onClose();
///   }
/// }
/// ```
mixin GetLifeCycleMixin {
  bool _initialized = false;
  bool _isClosed = false;

  /// Whether this controller should be auto-removed when not in use
  bool get autoRemove => true;

  /// Called when the controller is first created.
  /// Override this method to initialize your controller.
  @mustCallSuper
  void onInit() {
    _initialized = true;
    // Schedule onReady to be called after the first frame
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_isClosed) {
        onReady();
      }
    });
  }

  /// Called after the widget is rendered on the screen.
  /// This is called after onInit and after the first frame is drawn.
  /// Use this for operations that require the widget to be fully rendered.
  void onReady() {}

  /// Called when the controller is being disposed.
  /// Override this method to clean up resources.
  @mustCallSuper
  void onClose() {
    _isClosed = true;
  }

  /// Whether the controller has been initialized
  bool get initialized => _initialized;

  /// Whether the controller has been closed/disposed
  bool get isClosed => _isClosed;
}
