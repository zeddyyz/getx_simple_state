import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../instance/instance_manager.dart';
import '../simple/controllers.dart';
import 'get_builder.dart';
import 'getx_widget.dart';

/// A widget that waits for a [GetxController] to be registered and
/// rebuilds when the controller updates its state.
///
/// While the controller is not registered, it displays a [loadingWidget] or [SizedBox.shrink()].
/// Once the controller is registered, it calls the [builder] with the controller instance
/// and rebuilds whenever the controller state changes.
///
/// This is useful when you have a controller that is registered asynchronously
/// (e.g., after an API call or during app initialization) and you want to
/// display a loading state until the controller is ready.
///
/// Example usage:
/// ```dart
/// ControllerRegistrationListener<MyController>(
///   builder: (controller) => Text('Value: ${controller.value}'),
///   loadingWidget: CircularProgressIndicator(),
/// )
/// ```
///
/// With reactive updates:
/// ```dart
/// ControllerRegistrationListener<MyController>(
///   isAutoReactive: true, // Uses GetX instead of GetBuilder
///   builder: (controller) => Text('Count: ${controller.count.value}'),
/// )
/// ```
class ControllerRegistrationListener<T extends GetxController>
    extends StatefulWidget {
  /// The widget builder that receives the registered controller.
  final Widget Function(T controller) builder;

  /// The widget to display while the controller is not registered.
  /// Defaults to [SizedBox.shrink()].
  final Widget? loadingWidget;

  /// The polling interval to check for controller registration.
  /// Defaults to 100 milliseconds.
  final Duration pollingInterval;

  /// The maximum time to wait for registration before giving up.
  /// Defaults to 10 seconds.
  final Duration timeout;

  /// The tag of the controller to listen to.
  final String? tag;

  /// Whether to automatically rebuild when reactive (.obs) variables change.
  /// 
  /// If `true`, uses [GetX] widget which auto-tracks reactive variables.
  /// If `false` (default), uses [GetBuilder] which requires manual [update()] calls.
  final bool isAutoReactive;

  /// The function to call when the controller is first found/initialized.
  final VoidCallback? initState;

  /// Callback when the controller registration times out.
  final VoidCallback? onTimeout;

  /// Callback when an error occurs during registration waiting.
  final void Function(Object error)? onError;

  /// Creates a [ControllerRegistrationListener].
  const ControllerRegistrationListener({
    required this.builder,
    this.loadingWidget,
    this.pollingInterval = const Duration(milliseconds: 100),
    this.timeout = const Duration(seconds: 10),
    this.tag,
    this.isAutoReactive = false,
    this.initState,
    this.onTimeout,
    this.onError,
    super.key,
  });

  @override
  State<ControllerRegistrationListener<T>> createState() =>
      _ControllerRegistrationListenerState<T>();
}

class _ControllerRegistrationListenerState<T extends GetxController>
    extends State<ControllerRegistrationListener<T>> {
  /// Future that resolves when the controller is registered
  late Future<T?> _controllerFuture;
  bool _isDisposed = false;
  bool _hasExecutedInitCallback = false;

  @override
  void initState() {
    super.initState();
    _controllerFuture = _waitForControllerRegistration();
    _controllerFuture.then((controller) {
      if (!mounted || _hasExecutedInitCallback || controller == null) {
        return;
      }
      _hasExecutedInitCallback = true;
      widget.initState?.call();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  /// Polls for controller registration and returns the controller when registered.
  Future<T?> _waitForControllerRegistration() async {
    // Check if already registered
    if (Get.isRegistered<T>(tag: widget.tag)) {
      return Get.find<T>(tag: widget.tag);
    }

    final Stopwatch stopwatch = Stopwatch()..start();

    while (!Get.isRegistered<T>(tag: widget.tag)) {
      // Check if widget was disposed
      if (_isDisposed || !mounted) {
        _logDebug(
          'ControllerRegistrationListener<$T> was disposed before controller registration.',
        );
        return null;
      }

      // Wait for polling interval
      await Future.delayed(widget.pollingInterval);

      // Check again after delay
      if (_isDisposed || !mounted) {
        _logDebug(
          'ControllerRegistrationListener<$T> was disposed before controller registration.',
        );
        return null;
      }

      // Check for timeout
      if (stopwatch.elapsed > widget.timeout) {
        _logDebug(
          'Controller of type $T was not registered within ${widget.timeout}.',
        );
        widget.onTimeout?.call();
        return null;
      }
    }

    return Get.find<T>(tag: widget.tag);
  }

  void _logDebug(String message) {
    if (kDebugMode) {
      debugPrint('[ControllerRegistrationListener] $message');
    }
    widget.onError?.call(StateError(message));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T?>(
      future: _controllerFuture,
      builder: (BuildContext context, AsyncSnapshot<T?> snapshot) {
        // Still waiting for registration
        if (snapshot.connectionState == ConnectionState.waiting) {
          return widget.loadingWidget ?? const SizedBox.shrink();
        }

        // Controller found
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData &&
            snapshot.data != null) {
          if (widget.isAutoReactive) {
            // Use GetX for reactive updates
            return GetX<T>(
              tag: widget.tag,
              builder: (T controller) => widget.builder(controller),
            );
          } else {
            // Use GetBuilder for manual updates
            return GetBuilder<T>(
              tag: widget.tag,
              builder: (T controller) => widget.builder(controller),
            );
          }
        }

        // Error or timeout occurred
        return widget.loadingWidget ?? const SizedBox.shrink();
      },
    );
  }
}

/// Exception thrown when controller registration times out
class ControllerRegistrationTimeoutException implements Exception {
  final Type controllerType;
  final Duration timeout;
  final String? tag;

  ControllerRegistrationTimeoutException({
    required this.controllerType,
    required this.timeout,
    this.tag,
  });

  @override
  String toString() {
    final tagInfo = tag != null ? ' with tag "$tag"' : '';
    return 'ControllerRegistrationTimeoutException: '
        'Controller of type $controllerType$tagInfo was not registered within $timeout.';
  }
}

