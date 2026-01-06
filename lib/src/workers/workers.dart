import 'dart:async';

import '../rx_types/rx_impl.dart';

/// A worker that can be disposed
class Worker {
  final StreamSubscription _subscription;
  final void Function()? _onDispose;

  Worker._(this._subscription, [this._onDispose]);

  /// Whether this worker has been disposed
  bool _disposed = false;

  /// Whether this worker has been disposed
  bool get disposed => _disposed;

  /// Disposes this worker, stopping any further callbacks
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _subscription.cancel();
    _onDispose?.call();
  }

  /// Alias for [dispose]
  void call() => dispose();
}

/// Called every time the reactive value changes
///
/// Example:
/// ```dart
/// final count = 0.obs;
///
/// ever(count, (value) {
///   print('Count changed to: $value');
/// });
///
/// count.value = 1; // Prints: Count changed to: 1
/// count.value = 2; // Prints: Count changed to: 2
/// ```
Worker ever<T>(
  GetListenable<T> listener,
  void Function(T value) callback, {
  bool Function(T value)? condition,
  void Function(dynamic error)? onError,
  void Function()? onDone,
  bool? cancelOnError,
}) {
  StreamSubscription subscription = listener.stream.listen(
    (event) {
      if (condition == null || condition(event)) {
        callback(event);
      }
    },
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  return Worker._(subscription);
}

/// Called only the first time the reactive value changes
///
/// Example:
/// ```dart
/// final count = 0.obs;
///
/// once(count, (value) {
///   print('Count changed for the first time to: $value');
/// });
///
/// count.value = 1; // Prints: Count changed for the first time to: 1
/// count.value = 2; // No output - already triggered
/// ```
Worker once<T>(
  GetListenable<T> listener,
  void Function(T value) callback, {
  bool Function(T value)? condition,
  void Function(dynamic error)? onError,
  void Function()? onDone,
  bool? cancelOnError,
}) {
  late Worker worker;
  late StreamSubscription subscription;

  subscription = listener.stream.listen(
    (event) {
      if (condition == null || condition(event)) {
        callback(event);
        worker.dispose();
      }
    },
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  worker = Worker._(subscription);
  return worker;
}

/// Called at a regular interval, ignoring values that occur between intervals
///
/// This is useful for rate-limiting updates, such as API calls or analytics.
///
/// Example:
/// ```dart
/// final searchQuery = ''.obs;
///
/// interval(
///   searchQuery,
///   (value) => searchApi(value),
///   time: Duration(seconds: 1),
/// );
///
/// // If the user types quickly, only one API call is made per second
/// searchQuery.value = 'h';
/// searchQuery.value = 'he';
/// searchQuery.value = 'hel';
/// searchQuery.value = 'hell';
/// searchQuery.value = 'hello'; // Only this triggers callback after 1 second
/// ```
Worker interval<T>(
  GetListenable<T> listener,
  void Function(T value) callback, {
  Duration time = const Duration(seconds: 1),
  bool Function(T value)? condition,
  void Function(dynamic error)? onError,
  void Function()? onDone,
  bool? cancelOnError,
}) {
  bool isActive = false;
  Timer? timer;

  StreamSubscription subscription = listener.stream.listen(
    (event) {
      if (!isActive) {
        isActive = true;
        timer = Timer(time, () {
          if (condition == null || condition(event)) {
            callback(event);
          }
          isActive = false;
        });
      }
    },
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  return Worker._(subscription, () => timer?.cancel());
}

/// Called after the reactive value has stopped changing for the specified duration
///
/// This is useful for search fields where you want to wait for the user to stop
/// typing before making an API call.
///
/// Example:
/// ```dart
/// final searchQuery = ''.obs;
///
/// debounce(
///   searchQuery,
///   (value) => searchApi(value),
///   time: Duration(milliseconds: 500),
/// );
///
/// // If the user types quickly, only the final value triggers the callback
/// searchQuery.value = 'h';
/// searchQuery.value = 'he';
/// searchQuery.value = 'hello'; // Only this triggers callback after 500ms pause
/// ```
Worker debounce<T>(
  GetListenable<T> listener,
  void Function(T value) callback, {
  Duration time = const Duration(milliseconds: 500),
  bool Function(T value)? condition,
  void Function(dynamic error)? onError,
  void Function()? onDone,
  bool? cancelOnError,
}) {
  Timer? timer;
  T? latestValue;

  StreamSubscription subscription = listener.stream.listen(
    (event) {
      timer?.cancel();
      latestValue = event;
      timer = Timer(time, () {
        if (condition == null || condition(latestValue as T)) {
          callback(latestValue as T);
        }
      });
    },
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  return Worker._(subscription, () => timer?.cancel());
}

/// Listens to multiple reactive values and calls the callback when any of them change
///
/// Example:
/// ```dart
/// final firstName = 'John'.obs;
/// final lastName = 'Doe'.obs;
///
/// everAll(
///   [firstName, lastName],
///   (values) {
///     print('Name changed: ${values[0]} ${values[1]}');
///   },
/// );
/// ```
Worker everAll(
  List<GetListenable> listeners,
  void Function(List<dynamic> values) callback, {
  bool Function(List<dynamic> values)? condition,
  void Function(dynamic error)? onError,
  void Function()? onDone,
}) {
  List<StreamSubscription> subscriptions = [];
  bool isCancelled = false;

  void handleChange() {
    if (isCancelled) return;
    
    final values = listeners.map((l) => l.value).toList();
    if (condition == null || condition(values)) {
      callback(values);
    }
  }

  for (final listener in listeners) {
    final sub = listener.stream.listen(
      (_) => handleChange(),
      onError: onError,
      onDone: onDone,
    );
    subscriptions.add(sub);
  }

  // Create a combined subscription to cancel all at once
  return Worker._(
    subscriptions.first,
    () {
      isCancelled = true;
      for (final sub in subscriptions) {
        sub.cancel();
      }
    },
  );
}

