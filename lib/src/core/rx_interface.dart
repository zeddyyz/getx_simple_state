/// Core reactive interfaces
library;

import 'dart:async';

/// Interface for reactive values
abstract class RxInterface<T> {
  /// The current value
  T get value;

  /// Set the value
  set value(T val);

  /// Listen to value changes
  StreamSubscription<T> listen(
    void Function(T)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  });

  /// Close the reactive value
  void close();
}
