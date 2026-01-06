import 'dart:async';

import '../simple/controllers.dart';

/// Exception thrown when a controller is not found
class ControllerNotFoundException implements Exception {
  final Type type;
  final String? tag;

  ControllerNotFoundException(this.type, this.tag);

  @override
  String toString() {
    final tagInfo = tag != null ? ' with tag "$tag"' : '';
    return 'ControllerNotFoundException: Instance of $type$tagInfo not found. '
        'Make sure to call Get.put<$type>() or Get.putAsync<$type>() before Get.find<$type>().';
  }
}

/// A simple and efficient dependency injection container.
///
/// This class provides methods to register, find, and delete controller instances.
/// It supports both synchronous and asynchronous initialization.
///
/// Example:
/// ```dart
/// // Register a controller
/// Get.put(CounterController());
///
/// // Register with async initialization
/// await Get.putAsync(() async {
///   final service = ApiService();
///   await service.init();
///   return service;
/// });
///
/// // Find a registered controller
/// final controller = Get.find<CounterController>();
///
/// // Delete a controller
/// Get.delete<CounterController>();
/// ```
class Get {
  Get._();

  /// Internal storage for controller instances
  static final Map<String, _InstanceInfo> _instances = {};

  /// Generates a unique key for storing instances
  static String _getKey<T>(String? tag) {
    return '${T.toString()}${tag ?? ''}';
  }

  /// Registers an instance of a controller.
  ///
  /// If [permanent] is true, the instance will not be removed when calling
  /// [delete] unless [force] is set to true.
  ///
  /// Example:
  /// ```dart
  /// Get.put(CounterController());
  /// Get.put(UserController(), tag: 'admin');
  /// Get.put(AuthService(), permanent: true);
  /// ```
  static T put<T extends GetLifeCycleMixin>(
    T controller, {
    String? tag,
    bool permanent = false,
  }) {
    final key = _getKey<T>(tag);

    if (_instances.containsKey(key)) {
      return _instances[key]!.instance as T;
    }

    _instances[key] = _InstanceInfo(
      instance: controller,
      permanent: permanent,
      tag: tag,
    );

    controller.onInit();

    return controller;
  }

  /// Registers an instance of a controller with async initialization.
  ///
  /// This is useful when your controller needs async setup before being used.
  ///
  /// Example:
  /// ```dart
  /// await Get.putAsync<DatabaseService>(() async {
  ///   final db = DatabaseService();
  ///   await db.init();
  ///   return db;
  /// });
  /// ```
  static Future<T> putAsync<T extends GetLifeCycleMixin>(
    Future<T> Function() builder, {
    String? tag,
    bool permanent = false,
  }) async {
    final key = _getKey<T>(tag);

    if (_instances.containsKey(key)) {
      return _instances[key]!.instance as T;
    }

    final controller = await builder();

    _instances[key] = _InstanceInfo(
      instance: controller,
      permanent: permanent,
      tag: tag,
    );

    controller.onInit();

    return controller;
  }

  /// Lazily registers an instance that will be created when first accessed.
  ///
  /// The [builder] function is only called when [find] is first called.
  ///
  /// Example:
  /// ```dart
  /// Get.lazyPut(() => HeavyController());
  /// // Controller is only created when accessed:
  /// final controller = Get.find<HeavyController>();
  /// ```
  static void lazyPut<T extends GetLifeCycleMixin>(
    T Function() builder, {
    String? tag,
    bool permanent = false,
    bool fenix = false,
  }) {
    final key = _getKey<T>(tag);

    if (_instances.containsKey(key)) {
      return;
    }

    _instances[key] = _InstanceInfo(
      builder: builder,
      permanent: permanent,
      tag: tag,
      fenix: fenix,
    );
  }

  /// Finds a registered instance of a controller.
  ///
  /// Throws [ControllerNotFoundException] if the instance is not found.
  ///
  /// Example:
  /// ```dart
  /// final controller = Get.find<CounterController>();
  /// final adminController = Get.find<UserController>(tag: 'admin');
  /// ```
  static T find<T extends GetLifeCycleMixin>({String? tag}) {
    final key = _getKey<T>(tag);
    final info = _instances[key];

    if (info == null) {
      throw ControllerNotFoundException(T, tag);
    }

    // Handle lazy initialization
    if (info.instance == null && info.builder != null) {
      final controller = info.builder!() as T;
      info.instance = controller;
      controller.onInit();
    }

    return info.instance as T;
  }

  /// Checks if an instance is registered.
  ///
  /// Example:
  /// ```dart
  /// if (Get.isRegistered<CounterController>()) {
  ///   final controller = Get.find<CounterController>();
  /// }
  /// ```
  static bool isRegistered<T extends GetLifeCycleMixin>({String? tag}) {
    final key = _getKey<T>(tag);
    return _instances.containsKey(key);
  }

  /// Deletes a registered instance.
  ///
  /// If [force] is true, the instance will be deleted even if it's permanent.
  ///
  /// Returns true if the instance was successfully deleted.
  ///
  /// Example:
  /// ```dart
  /// Get.delete<CounterController>();
  /// Get.delete<AuthService>(force: true); // Force delete permanent service
  /// ```
  static bool delete<T extends GetLifeCycleMixin>({
    String? tag,
    bool force = false,
  }) {
    final key = _getKey<T>(tag);
    final info = _instances[key];

    if (info == null) {
      return false;
    }

    if (info.permanent && !force) {
      return false;
    }

    if (info.instance != null) {
      info.instance!.onClose();

      // Dispose if it's a ListNotifier (GetxController)
      if (info.instance is GetxController) {
        (info.instance as GetxController).dispose();
      }
    }

    // If fenix is enabled, keep the builder for recreation
    if (info.fenix && !force) {
      info.instance = null;
      return true;
    }

    _instances.remove(key);
    return true;
  }

  /// Deletes all registered instances.
  ///
  /// If [force] is true, permanent instances will also be deleted.
  static void deleteAll({bool force = false}) {
    final keys = _instances.keys.toList();

    for (final key in keys) {
      final info = _instances[key]!;

      if (info.permanent && !force) {
        continue;
      }

      if (info.instance != null) {
        info.instance!.onClose();

        if (info.instance is GetxController) {
          (info.instance as GetxController).dispose();
        }
      }

      if (!info.fenix || force) {
        _instances.remove(key);
      } else {
        info.instance = null;
      }
    }
  }

  /// Reloads a controller by deleting and recreating it.
  ///
  /// Only works with controllers registered via [lazyPut].
  ///
  /// Example:
  /// ```dart
  /// Get.reload<CounterController>();
  /// ```
  static void reload<T extends GetLifeCycleMixin>({
    String? tag,
    bool force = false,
  }) {
    final key = _getKey<T>(tag);
    final info = _instances[key];

    if (info == null || info.builder == null) {
      return;
    }

    delete<T>(tag: tag, force: force);

    // Re-register with lazyPut if fenix is enabled
    if (info.fenix) {
      lazyPut<T>(
        info.builder as T Function(),
        tag: tag,
        permanent: info.permanent,
        fenix: true,
      );
    }
  }

  /// Creates a new instance without registering it.
  ///
  /// Useful for creating temporary instances.
  static T create<T extends GetLifeCycleMixin>(T Function() builder) {
    final controller = builder();
    controller.onInit();
    return controller;
  }

  /// Resets the entire instance registry.
  /// Only use this for testing purposes.
  static void reset() {
    _instances.clear();
  }
}

/// Internal class to store instance information
class _InstanceInfo<T extends GetLifeCycleMixin> {
  T? instance;
  final T Function()? builder;
  final bool permanent;
  final String? tag;
  final bool fenix;

  _InstanceInfo({
    this.instance,
    this.builder,
    this.permanent = false,
    this.tag,
    this.fenix = false,
  });
}

