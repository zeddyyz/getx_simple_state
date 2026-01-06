/// Core typedefs for the state management system
library;

import 'package:flutter/widgets.dart';

/// Callback to dispose a listener
typedef Disposer = void Function();

/// State update callback
typedef GetStateUpdate = void Function();

/// Widget builder callback
typedef WidgetCallback = Widget Function();

/// Value builder update callback
typedef ValueBuilderUpdateCallback<T> = void Function(T snapshot);

/// Value builder widget builder
typedef ValueBuilderBuilder<T> = Widget Function(T snapshot, ValueBuilderUpdateCallback<T> updater);

/// Notifier builder for state widgets
typedef NotifierBuilder<T> = Widget Function(T state);

/// Futurize callback
typedef FuturizeCallback<T> = Future<T> Function(VoidCallback fn);

/// Void callback
typedef VoidCallback = void Function();
