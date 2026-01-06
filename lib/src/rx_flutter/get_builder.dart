import 'package:flutter/widgets.dart';

import '../instance/instance_manager.dart';
import '../simple/controllers.dart';
import '../simple/list_notifier.dart';
import '../core/typedefs.dart';

/// A widget that rebuilds when [update()] is called on the controller.
///
/// This widget is used for "simple" state management where you manually
/// call [update()] on the controller to trigger rebuilds.
///
/// Unlike [Obx], which automatically tracks reactive variables, [GetBuilder]
/// only rebuilds when [update()] is explicitly called.
///
/// Example:
/// ```dart
/// class CounterController extends GetxController {
///   int count = 0;
///
///   void increment() {
///     count++;
///     update(); // Triggers GetBuilder rebuild
///   }
/// }
///
/// GetBuilder<CounterController>(
///   init: CounterController(),
///   builder: (controller) => Text('Count: ${controller.count}'),
/// )
/// ```
///
/// You can also use [id] to create separate update groups:
/// ```dart
/// GetBuilder<CounterController>(
///   id: 'counter',
///   builder: (controller) => Text('Count: ${controller.count}'),
/// )
///
/// // In controller:
/// update(['counter']); // Only updates widgets with id 'counter'
/// ```
class GetBuilder<T extends GetxController> extends StatefulWidget {
  /// The widget builder that receives the controller
  final NotifierBuilder<T> builder;

  /// Optional: Initialize a new controller instance
  final T? init;

  /// Whether to use a global key for this widget
  final bool global;

  /// Optional: A function to create the controller
  final T Function()? initController;

  /// Optional: Called when the state is first created
  final void Function(GetBuilderState<T> state)? initState;

  /// Optional: Called when the widget is disposed
  final void Function(GetBuilderState<T> state)? dispose;

  /// Optional: Called when dependencies change
  final void Function(GetBuilderState<T> state)? didChangeDependencies;

  /// Optional: Called when the widget is updated
  final void Function(GetBuilder<T> oldWidget, GetBuilderState<T> state)?
      didUpdateWidget;

  /// Optional: An ID for targeted updates
  /// When [update([id])] is called, only GetBuilders with matching [id] rebuild
  final Object? id;

  /// A unique tag to find the controller in the registry
  final String? tag;

  /// Whether to automatically remove the controller when the widget is disposed
  /// Defaults to false
  final bool autoRemove;

  /// Whether to assign the controller's ID to this widget
  final bool assignId;

  /// Creates a GetBuilder widget
  const GetBuilder({
    super.key,
    required this.builder,
    this.init,
    this.global = true,
    this.initController,
    this.initState,
    this.dispose,
    this.didChangeDependencies,
    this.didUpdateWidget,
    this.id,
    this.tag,
    this.autoRemove = false,
    this.assignId = false,
  });

  @override
  GetBuilderState<T> createState() => GetBuilderState<T>();
}

/// The state for [GetBuilder]
class GetBuilderState<T extends GetxController> extends State<GetBuilder<T>>
    with _GetBuilderMixin<T> {
  T? _controller;
  bool _isCreator = false;
  VoidCallback? _remove;
  Object? _activeId;

  @override
  T get controller {
    if (_controller == null) {
      throw StateError(
        'Controller of type $T not found. Make sure to provide an init '
        'parameter or register it with Get.put<$T>() before using GetBuilder.',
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
    } else if (widget.initController != null) {
      _controller = widget.initController!();
      _isCreator = true;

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

    // Set up listener
    if (_controller != null) {
      _activeId = widget.id;

      if (_activeId == null) {
        _remove = _controller!.addListener(_update);
      } else {
        _remove = _controller!.addListenerId(_activeId, _update);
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
  void didUpdateWidget(GetBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle ID changes
    if (widget.id != _activeId) {
      // Remove old listener
      _remove?.call();
      _activeId = widget.id;

      // Add new listener
      if (_controller != null) {
        if (_activeId == null) {
          _remove = _controller!.addListener(_update);
        } else {
          _remove = _controller!.addListenerId(_activeId, _update);
        }
      }
    }

    widget.didUpdateWidget?.call(oldWidget, this);
  }

  @override
  void dispose() {
    widget.dispose?.call(this);

    _remove?.call();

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
    return widget.builder(controller);
  }
}

/// A mixin for GetBuilder state management
mixin _GetBuilderMixin<T extends GetxController> on State<GetBuilder<T>> {
  T get controller;
}

/// A simplified version of GetBuilder that only requires a builder
class SimpleBuilder extends StatefulWidget {
  /// The widget builder
  final WidgetCallback builder;

  const SimpleBuilder({
    super.key,
    required this.builder,
  });

  @override
  State<SimpleBuilder> createState() => _SimpleBuilderState();
}

class _SimpleBuilderState extends State<SimpleBuilder> {
  final _notifier = ListNotifierSingle();

  void _update() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    _notifier.addListener(_update);
  }

  @override
  void dispose() {
    _notifier.removeListener(_update);
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Notifier.instance.append(
      NotifyData(
        disposers: [],
        updater: _update,
        throwException: false,
      ),
      widget.builder,
    );
  }
}

