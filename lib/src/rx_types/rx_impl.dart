import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/rx_interface.dart';
import '../simple/list_notifier.dart';

/// Base class for reactive values that manages all the stream logic for any Type.
class GetListenable<T> extends ListNotifierSingle implements RxInterface<T> {
  GetListenable(T val) : _value = val;

  StreamController<T>? _controller;

  StreamController<T> get subject {
    if (_controller == null) {
      _controller = StreamController<T>.broadcast(onCancel: addListener(_streamListener));
      _controller?.add(_value);
    }
    return _controller!;
  }

  void _streamListener() {
    _controller?.add(_value);
  }

  @override
  @mustCallSuper
  void close() {
    removeListener(_streamListener);
    _controller?.close();
    dispose();
  }

  Stream<T> get stream {
    return subject.stream;
  }

  T _value;

  @override
  T get value {
    reportRead();
    return _value;
  }

  void _notify() {
    refresh();
  }

  set value(T newValue) {
    if (_value == newValue) return;
    _value = newValue;
    _notify();
  }

  T? call([T? v]) {
    if (v != null) {
      value = v;
    }
    return value;
  }

  @override
  StreamSubscription<T> listen(
    void Function(T)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => stream.listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError ?? false,
  );

  @override
  String toString() => value.toString();
}

/// global object that registers against reactive widgets, and allows the
/// reactivity of those Widgets and Rx values.
mixin RxObjectMixin<T> on GetListenable<T> {
  /// Makes this Rx looks like a function so you can update a new
  /// value using `rx(someOtherValue)`. Practical to assign the Rx directly
  /// to some Widget that has a signature ::onChange( value )
  ///
  /// Example:
  /// ```
  /// final myText = 'GetX rocks!'.obs;
  ///
  /// // in your Constructor, just to check it works :P
  /// ever( myText, print ) ;
  ///
  /// // in your build(BuildContext) {
  /// TextField(
  ///   onChanged: myText,
  /// ),
  ///```
  @override
  T call([T? v]) {
    if (v != null) {
      value = v;
    }
    return value;
  }

  bool firstRebuild = true;
  bool sentToStream = false;

  /// Same as `toString()` but using a getter.
  String get string => value.toString();

  @override
  String toString() => value.toString();

  /// Returns the json representation of `value`.
  dynamic toJson() => value;

  /// This equality override works for _RxImpl instances and the internal
  /// values.
  @override
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object o) {
    if (o is T) return value == o;
    if (o is RxObjectMixin<T>) return value == o.value;
    return false;
  }

  @override
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => value.hashCode;

  /// Updates the [value] and adds it to the stream, updating the observer
  /// Widget, only if it's different from the previous value.
  @override
  set value(T val) {
    if (isDisposed) return;
    sentToStream = false;
    if (value == val && !firstRebuild) return;
    firstRebuild = false;
    sentToStream = true;
    super.value = val;
  }

  /// Returns a [StreamSubscription] similar to [listen], but with the
  /// added benefit that it primes the stream with the current [value], rather
  /// than waiting for the next [value]. This should not be called in [onInit]
  /// or anywhere else during the build process.
  StreamSubscription<T> listenAndPump(
    void Function(T event) onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final subscription = listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );

    subject.add(value);

    return subscription;
  }

  /// Binds an existing `Stream<T>` to this `Rx<T>` to keep the values in sync.
  /// You can bind multiple sources to update the value.
  /// Closing the subscription will happen automatically when the observer
  /// Widget gets unmounted from the Widget tree.
  void bindStream(Stream<T> stream) {
    final sub = stream.listen((va) => value = va);
    reportAdd(sub.cancel);
  }
}

/// Base Rx class that manages all the stream logic for any Type.
abstract class _RxImpl<T> extends GetListenable<T> with RxObjectMixin<T> {
  _RxImpl(super.initial);

  void addError(Object error, [StackTrace? stackTrace]) {
    subject.addError(error, stackTrace);
  }

  Stream<R> map<R>(R Function(T? data) mapper) => stream.map(mapper);

  /// Uses a callback to update [value] internally, similar to [refresh],
  /// but provides the current value as the argument.
  /// Makes sense for custom Rx types (like Models).
  ///
  /// Sample:
  /// ```
  ///  class Person {
  ///     String name, last;
  ///     int age;
  ///     Person({this.name, this.last, this.age});
  ///     @override
  ///     String toString() => '$name $last, $age years old';
  ///  }
  ///
  /// final person = Person(name: 'John', last: 'Doe', age: 18).obs;
  /// person.update((person) {
  ///   person.name = 'Roi';
  /// });
  /// print( person );
  /// ```
  void update(T Function(T? val) fn) {
    value = fn(value);
  }

  /// Triggers listeners even if the value is the same.
  /// This is useful for animations or other scenarios where you want to
  /// trigger a rebuild even with the same value.
  ///
  /// Sample:
  /// ```
  /// Rx<Int> secondsRx = RxInt();
  /// secondsRx.listen((value) => print("$value seconds set"));
  ///
  /// secondsRx.call(2);      // This won't trigger any listener, since the value is the same
  /// secondsRx.trigger(2);   // This will trigger the listener independently from the value.
  /// ```
  void trigger(T v) {
    var firstRebuild = this.firstRebuild;
    value = v;
    // If it's not the first rebuild, the listeners have been called already
    // So we won't call them again.
    if (!firstRebuild && !sentToStream) {
      subject.add(v);
    }
  }
}

/// Foundation class used for custom `Types` outside the common native Dart
/// types.
/// For example, any custom "Model" class, like User().obs will use `Rx` as
/// wrapper.
class Rx<T> extends _RxImpl<T> {
  Rx(super.initial);

  @override
  dynamic toJson() {
    try {
      return (value as dynamic)?.toJson();
    } on Exception catch (_) {
      throw '$T has not method [toJson]';
    }
  }
}

/// Nullable version of Rx
class Rxn<T> extends Rx<T?> {
  Rxn([super.initial]);

  @override
  dynamic toJson() {
    try {
      return (value as dynamic)?.toJson();
    } on Exception catch (_) {
      throw '$T has not method [toJson]';
    }
  }
}

/// Reactive String
class RxString extends Rx<String> {
  RxString(super.initial);
}

/// Reactive int
class RxInt extends Rx<int> {
  RxInt(super.initial);
}

/// Reactive double
class RxDouble extends Rx<double> {
  RxDouble(super.initial);
}

/// Reactive bool
class RxBool extends Rx<bool> {
  RxBool(super.initial);
  @override
  String toString() {
    return value ? "true" : "false";
  }
}

/// Nullable reactive bool
class RxnBool extends Rx<bool?> {
  RxnBool([super.initial]);
  @override
  String toString() {
    return "$value";
  }
}

/// Nullable reactive int
class RxnInt extends Rx<int?> {
  RxnInt([super.initial]);
  
  /// Adds [other] to this value.
  RxnInt operator +(int other) {
    if (value != null) {
      value = value! + other;
    }
    return this;
  }

  /// Subtracts [other] from this value.
  RxnInt operator -(int other) {
    if (value != null) {
      value = value! - other;
    }
    return this;
  }
}

/// Nullable reactive double
class RxnDouble extends Rx<double?> {
  RxnDouble([super.initial]);
  
  /// Adds [other] to this value.
  RxnDouble operator +(double other) {
    if (value != null) {
      value = value! + other;
    }
    return this;
  }

  /// Subtracts [other] from this value.
  RxnDouble operator -(double other) {
    if (value != null) {
      value = value! - other;
    }
    return this;
  }
}

/// Nullable reactive String
class RxnString extends Rx<String?> {
  RxnString([super.initial]);
  
  /// Whether the string is empty or null.
  bool get isNullOrEmpty => value == null || value!.isEmpty;
  
  /// Whether the string is not empty and not null.
  bool get isNotNullOrEmpty => !isNullOrEmpty;
}

/// Reactive List - A reactive wrapper around List<E>
///
/// This class provides reactive functionality for lists. Instead of implementing
/// List<E> directly (which causes method conflicts), it provides convenient
/// methods that delegate to the underlying list and trigger reactivity.
class RxList<E> extends _RxImpl<List<E>> {
  RxList([List<E>? initial]) : super(initial ?? <E>[]);

  // Convenient getters that delegate to the underlying list
  Iterator<E> get iterator => value.iterator;
  int get length => value.length;
  bool get isEmpty => value.isEmpty;
  bool get isNotEmpty => value.isNotEmpty;
  E get first => value.first;
  E get last => value.last;
  Iterable<E> get reversed => value.reversed;
  E get single => value.single;

  // Operators
  E operator [](int index) => value[index];

  void operator []=(int index, E val) {
    value[index] = val;
    refresh();
  }

  List<E> operator +(List<E> other) => value + other;

  // Modification methods that trigger reactivity
  void add(E item) {
    value.add(item);
    refresh();
  }

  void addAll(Iterable<E> items) {
    value.addAll(items);
    refresh();
  }

  void clear() {
    value.clear();
    refresh();
  }

  bool remove(Object? item) {
    final result = value.remove(item);
    if (result) refresh();
    return result;
  }

  E removeAt(int index) {
    final result = value.removeAt(index);
    refresh();
    return result;
  }

  E removeLast() {
    final result = value.removeLast();
    refresh();
    return result;
  }

  E removeFirst() {
    if (value.isEmpty) throw StateError('No element');
    final result = value.removeAt(0);
    refresh();
    return result;
  }

  void removeWhere(bool Function(E element) test) {
    value.removeWhere(test);
    refresh();
  }

  void retainWhere(bool Function(E element) test) {
    value.retainWhere(test);
    refresh();
  }

  void insert(int index, E item) {
    value.insert(index, item);
    refresh();
  }

  void insertAll(int index, Iterable<E> iterable) {
    value.insertAll(index, iterable);
    refresh();
  }

  void sort([int Function(E a, E b)? compare]) {
    value.sort(compare);
    refresh();
  }

  void shuffle([Random? random]) {
    value.shuffle(random);
    refresh();
  }

  void setRange(int start, int end, Iterable<E> iterable, [int skipCount = 0]) {
    value.setRange(start, end, iterable, skipCount);
    refresh();
  }

  void removeRange(int start, int end) {
    value.removeRange(start, end);
    refresh();
  }

  void fillRange(int start, int end, [E? fillValue]) {
    value.fillRange(start, end, fillValue);
    refresh();
  }

  void replaceRange(int start, int end, Iterable<E> replacements) {
    value.replaceRange(start, end, replacements);
    refresh();
  }

  void setAll(int index, Iterable<E> iterable) {
    value.setAll(index, iterable);
    refresh();
  }

  set length(int newLength) {
    value.length = newLength;
    refresh();
  }

  set first(E val) {
    value.first = val;
    refresh();
  }

  set last(E val) {
    value.last = val;
    refresh();
  }

  // Query methods (no reactivity needed)
  bool contains(Object? element) => value.contains(element);
  int indexOf(E element, [int start = 0]) => value.indexOf(element, start);
  int lastIndexOf(E element, [int? start]) => value.lastIndexOf(element, start);
  int indexWhere(bool Function(E element) test, [int start = 0]) => value.indexWhere(test, start);
  int lastIndexWhere(bool Function(E element) test, [int? start]) =>
      value.lastIndexWhere(test, start);

  // Transformation methods (return new collections, no reactivity needed)
  Iterable<E> followedBy(Iterable<E> other) => value.followedBy(other);
  Iterable<T> mapElements<T>(T Function(E e) toElement) => value.map(toElement);
  E reduce(E Function(E value, E element) combine) => value.reduce(combine);
  T fold<T>(T initialValue, T Function(T previousValue, E element) combine) =>
      value.fold(initialValue, combine);
  Iterable<E> where(bool Function(E element) test) => value.where(test);
  Iterable<T> whereType<T>() => value.whereType<T>();
  Iterable<T> expand<T>(Iterable<T> Function(E element) toElements) => value.expand(toElements);
  void forEach(void Function(E element) action) => value.forEach(action);
  bool every(bool Function(E element) test) => value.every(test);
  bool any(bool Function(E element) test) => value.any(test);
  List<E> sublist(int start, [int? end]) => value.sublist(start, end);
  Iterable<E> getRange(int start, int end) => value.getRange(start, end);
  Map<int, E> asMap() => value.asMap();
  Iterable<E> take(int count) => value.take(count);
  Iterable<E> takeWhile(bool Function(E value) test) => value.takeWhile(test);
  Iterable<E> skip(int count) => value.skip(count);
  Iterable<E> skipWhile(bool Function(E value) test) => value.skipWhile(test);
  String join([String separator = ""]) => value.join(separator);
  E firstWhere(bool Function(E element) test, {E Function()? orElse}) =>
      value.firstWhere(test, orElse: orElse);
  E lastWhere(bool Function(E element) test, {E Function()? orElse}) =>
      value.lastWhere(test, orElse: orElse);
  E singleWhere(bool Function(E element) test, {E Function()? orElse}) =>
      value.singleWhere(test, orElse: orElse);
  E elementAt(int index) => value.elementAt(index);
  List<E> toList({bool growable = true}) => value.toList(growable: growable);
  Set<E> toSet() => value.toSet();
  List<R> cast<R>() => value.cast<R>();
}

/// Extensions to make reactive values easier to use
extension StringExtension on String {
  /// Returns a `RxString` with [this] `String` as initial value.
  RxString get obs => RxString(this);
}

extension IntExtension on int {
  /// Returns a `RxInt` with [this] `int` as initial value.
  RxInt get obs => RxInt(this);
}

extension DoubleExtension on double {
  /// Returns a `RxDouble` with [this] `double` as initial value.
  RxDouble get obs => RxDouble(this);
}

extension BoolExtension on bool {
  /// Returns a `RxBool` with [this] `bool` as initial value.
  RxBool get obs => RxBool(this);
}

extension RxT<T extends Object> on T {
  /// Returns a `Rx` instance with [this] `T` as initial value.
  Rx<T> get obs => Rx<T>(this);
}

extension ListExtension<E> on List<E> {
  /// Returns a `RxList` with [this] `List` as initial value.
  RxList<E> get obs => RxList<E>(this);
}

extension RxBoolExt on Rx<bool> {
  bool get isTrue => value;

  bool get isFalse => !isTrue;

  bool operator &(bool other) => other && value;

  bool operator |(bool other) => other || value;

  bool operator ^(bool other) => !other == value;

  /// Toggles the bool [value] between false and true.
  /// A shortcut for `flag.value = !flag.value;`
  void toggle() {
    call(!value);
  }
}

extension RxnBoolExt on Rx<bool?> {
  bool? get isTrue => value;

  bool? get isFalse {
    if (value != null) return !isTrue!;
    return null;
  }

  bool? operator &(bool other) {
    if (value != null) {
      return other && value!;
    }
    return null;
  }

  bool? operator |(bool other) {
    if (value != null) {
      return other || value!;
    }
    return null;
  }

  bool? operator ^(bool other) => !other == value;

  /// Toggles the bool [value] between false and true.
  /// A shortcut for `flag.value = !flag.value;`
  void toggle() {
    if (value != null) {
      call(!value!);
    }
  }
}
