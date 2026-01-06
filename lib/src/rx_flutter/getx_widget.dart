import 'package:flutter/widgets.dart';

import '../instance/instance_manager.dart';
import '../simple/controllers.dart';
import '../simple/list_notifier.dart';
import '../core/typedefs.dart';

/// A reactive widget that automatically rebuilds when reactive variables change.
///
/// [GetX] combines the functionality of [GetBuilder] and [Obx], providing both
/// controller access and automatic reactive updates.
///
/// Unlike [GetBuilder] which requires manual [update()] calls, [GetX] automatically
/// detects changes to any reactive (.obs) variables accessed in the builder.
///
/// Example:
/// ```dart
/// class CounterController extends GetxController {
///   final count = 0.obs;
///   void increment() => count.value++;
/// }
///
/// GetX<CounterController>(
///   init: CounterController(),
///   builder: (controller) => Text('Count: ${controller.count.value}'),
/// )
/// ```
class GetX<T extends GetxController> extends StatefulWidget {
  /// The widget builder that receives the controller
  final NotifierBuilder<T> builder;

  /// Optional: Initialize a new controller instance
  final T? init;

  /// A unique tag to find the controller in the registry
  final String? tag;

  /// Whether this widget creates the controller (for lifecycle management)
  final bool global;

  /// Whether to automatically remove the controller when the widget is disposed
  /// Defaults to false
  final bool autoRemove;

  /// Whether to assign a unique ID to this widget
  final bool assignId;

  /// Optional: Called when the state is first created
  final void Function(GetXState<T> state)? initState;

  /// Optional: Called when the widget is disposed
  final void Function(GetXState<T> state)? dispose;

  /// Optional: Called when dependencies change
  final void Function(GetXState<T> state)? didChangeDependencies;

  /// Optional: Called when the widget is updated
  final void Function(GetX<T> oldWidget, GetXState<T> state)? didUpdateWidget;

  /// Creates a GetX widget
  const GetX({
    super.key,
    required this.builder,
    this.init,
    this.tag,
    this.global = true,
    this.autoRemove = false,
    this.assignId = false,
    this.initState,
    this.dispose,
    this.didChangeDependencies,
    this.didUpdateWidget,
  });

  @override
  GetXState<T> createState() => GetXState<T>();
}

/// The state for [GetX]
class GetXState<T extends GetxController> extends State<GetX<T>> {
  T? _controller;
  bool _isCreator = false;
  List<Disposer> _disposers = [];

  /// The controller associated with this widget
  T get controller {
    if (_controller == null) {
      throw StateError(
        'Controller of type $T not found. Make sure to provide an init '
        'parameter or register it with Get.put<$T>() before using GetX.',
      );
    }
    return _controller!;
  }

  @override
  void initState() {
    super.initState();

    // Try to find existing controller or create new one
    if (widget.init != null) {
      _controller = widget.init;
      _isCreator = true;

      // Register if global
      if (widget.global && !Get.isRegistered<T>(tag: widget.tag)) {
        Get.put<T>(_controller!, tag: widget.tag);
      }

      if (!_controller!.initialized) {
        _controller!.onInit();
      }
    } else {
      // Try to find in registry
      if (Get.isRegistered<T>(tag: widget.tag)) {
        _controller = Get.find<T>(tag: widget.tag);
      }
    }

    widget.initState?.call(this);
  }

  void _update() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.didChangeDependencies?.call(this);
  }

  @override
  void didUpdateWidget(GetX<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.didUpdateWidget?.call(oldWidget, this);
  }

  @override
  void dispose() {
    widget.dispose?.call(this);

    // Dispose all listeners
    for (final disposer in _disposers) {
      disposer();
    }
    _disposers.clear();

    if (_isCreator && widget.autoRemove && _controller != null) {
      if (widget.global) {
        Get.delete<T>(tag: widget.tag, force: true);
      } else {
        _controller!.onClose();
        _controller!.dispose();
      }
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Clear previous disposers
    for (final disposer in _disposers) {
      disposer();
    }
    _disposers = [];

    return Notifier.instance.append(
      NotifyData(
        disposers: _disposers,
        updater: _update,
      ),
      () => widget.builder(controller),
    );
  }
}

/// A convenience widget that provides access to a controller without reactivity.
///
/// Use this when you just need access to a controller instance in your widget tree
/// without automatic rebuilds.
///
/// Example:
/// ```dart
/// class CounterController extends GetxController {
///   int count = 0;
///   void increment() => count++;
/// }
///
/// GetView<CounterController>(
///   builder: (controller) => ElevatedButton(
///     onPressed: controller.increment,
///     child: Text('Increment'),
///   ),
/// )
/// ```
class GetView<T extends GetxController> extends StatelessWidget {
  /// The widget builder that receives the controller
  final NotifierBuilder<T> builder;

  /// A unique tag to find the controller in the registry
  final String? tag;

  /// Creates a GetView widget
  const GetView({
    super.key,
    required this.builder,
    this.tag,
  });

  /// Gets the controller from the registry
  T get controller => Get.find<T>(tag: tag);

  @override
  Widget build(BuildContext context) {
    return builder(controller);
  }
}

