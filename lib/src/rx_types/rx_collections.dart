import 'rx_impl.dart';

/// A reactive Map implementation
///
/// RxMap provides reactive functionality for maps. Changes to the map
/// automatically trigger UI rebuilds in Obx/GetX widgets.
///
/// Example:
/// ```dart
/// final users = <String, User>{}.obs;
/// // or
/// final users = RxMap<String, User>();
///
/// // In widget
/// Obx(() => Text('Users: ${users.length}'))
///
/// // Modifications trigger updates
/// users['john'] = User(name: 'John');
/// users.remove('john');
/// ```
class RxMap<K, V> extends Rx<Map<K, V>> {
  RxMap([Map<K, V>? initial]) : super(initial ?? <K, V>{});

  // Map-like interface
  
  /// Returns the value for the given [key], or null if [key] is not in the map.
  V? operator [](Object? key) => value[key];

  /// Associates the [key] with the given [value] and triggers update.
  void operator []=(K key, V val) {
    value[key] = val;
    refresh();
  }

  /// The number of key/value pairs in the map.
  int get length => value.length;

  /// Whether there are no key/value pairs in the map.
  bool get isEmpty => value.isEmpty;

  /// Whether there is at least one key/value pair in the map.
  bool get isNotEmpty => value.isNotEmpty;

  /// The keys of this map.
  Iterable<K> get keys => value.keys;

  /// The values of this map.
  Iterable<V> get values => value.values;

  /// The map entries of this map.
  Iterable<MapEntry<K, V>> get entries => value.entries;

  /// Whether this map contains the given [key].
  bool containsKey(Object? key) => value.containsKey(key);

  /// Whether this map contains the given [value].
  bool containsValue(Object? val) => value.containsValue(val);

  /// Adds all key/value pairs of [other] to this map.
  void addAll(Map<K, V> other) {
    value.addAll(other);
    refresh();
  }

  /// Adds all key/value pairs of [newEntries] to this map.
  void addEntries(Iterable<MapEntry<K, V>> newEntries) {
    value.addEntries(newEntries);
    refresh();
  }

  /// Removes [key] and its associated value from the map.
  V? remove(Object? key) {
    final result = value.remove(key);
    refresh();
    return result;
  }

  /// Removes all entries from the map.
  void clear() {
    value.clear();
    refresh();
  }

  /// Removes all entries that satisfy the given [test].
  void removeWhere(bool Function(K key, V value) test) {
    value.removeWhere(test);
    refresh();
  }

  /// Look up the value of [key], or add a new entry if it isn't there.
  V putIfAbsent(K key, V Function() ifAbsent) {
    final result = value.putIfAbsent(key, ifAbsent);
    refresh();
    return result;
  }

  /// Updates the value for the provided [key].
  void updateKey(K key, V Function(V value) updateFn, {V Function()? ifAbsent}) {
    value.update(key, updateFn, ifAbsent: ifAbsent);
    refresh();
  }

  /// Updates all values.
  void updateAll(V Function(K key, V value) updateFn) {
    value.updateAll(updateFn);
    refresh();
  }

  /// Applies [action] to each key/value pair of the map.
  void forEach(void Function(K key, V value) action) => value.forEach(action);

  /// Returns a new map where all entries satisfy [test].
  Map<K, V> whereMap(bool Function(K key, V value) test) {
    return Map.fromEntries(value.entries.where((e) => test(e.key, e.value)));
  }

  /// Returns a new map with the results of calling [convert] on each entry.
  Map<K2, V2> mapEntries<K2, V2>(MapEntry<K2, V2> Function(K key, V value) convert) {
    return value.map(convert);
  }

  /// Returns a modifiable view of this map as having K2 keys and V2 values.
  Map<K2, V2> cast<K2, V2>() => value.cast<K2, V2>();
}

/// A reactive Set implementation
///
/// RxSet provides reactive functionality for sets. Changes to the set
/// automatically trigger UI rebuilds in Obx/GetX widgets.
///
/// Example:
/// ```dart
/// final tags = <String>{}.obs;
/// // or
/// final tags = RxSet<String>();
///
/// // In widget
/// Obx(() => Text('Tags: ${tags.length}'))
///
/// // Modifications trigger updates
/// tags.add('flutter');
/// tags.remove('flutter');
/// ```
class RxSet<E> extends Rx<Set<E>> {
  RxSet([Set<E>? initial]) : super(initial ?? <E>{});

  // Set-like interface

  /// The number of elements in the set.
  int get length => value.length;

  /// Whether the set is empty.
  bool get isEmpty => value.isEmpty;

  /// Whether the set is not empty.
  bool get isNotEmpty => value.isNotEmpty;

  /// An iterator over the elements of this set.
  Iterator<E> get iterator => value.iterator;

  /// The first element of the set.
  E get first => value.first;

  /// The last element of the set.
  E get last => value.last;

  /// The single element of the set.
  E get single => value.single;

  /// Whether [element] is in the set.
  bool contains(Object? element) => value.contains(element);

  /// Adds [element] to the set and triggers update.
  bool add(E element) {
    final result = value.add(element);
    if (result) refresh();
    return result;
  }

  /// Adds all [elements] to the set and triggers update.
  void addAll(Iterable<E> elements) {
    value.addAll(elements);
    refresh();
  }

  /// Removes [element] from the set and triggers update.
  bool remove(Object? element) {
    final result = value.remove(element);
    if (result) refresh();
    return result;
  }

  /// Removes all elements that satisfy [test] and triggers update.
  void removeWhere(bool Function(E element) test) {
    value.removeWhere(test);
    refresh();
  }

  /// Removes all elements that don't satisfy [test] and triggers update.
  void retainWhere(bool Function(E element) test) {
    value.retainWhere(test);
    refresh();
  }

  /// Removes all elements from the set and triggers update.
  void clear() {
    value.clear();
    refresh();
  }

  /// Returns the intersection of this set and [other].
  Set<E> intersection(Set<Object?> other) => value.intersection(other);

  /// Returns the union of this set and [other].
  Set<E> union(Set<E> other) => value.union(other);

  /// Returns the difference of this set and [other].
  Set<E> difference(Set<Object?> other) => value.difference(other);

  /// Whether this set contains all elements of [other].
  bool containsAll(Iterable<Object?> other) => value.containsAll(other);

  /// Removes all elements of [other] from this set.
  void removeAll(Iterable<Object?> elements) {
    value.removeAll(elements);
    refresh();
  }

  /// Removes all elements not in [other] from this set.
  void retainAll(Iterable<Object?> elements) {
    value.retainAll(elements);
    refresh();
  }

  /// Returns a new list containing the elements of this set.
  List<E> toList({bool growable = true}) => value.toList(growable: growable);

  /// Returns a new set containing the elements of this set.
  Set<E> toSet() => value.toSet();

  /// Looks up an element equal to [object].
  E? lookup(Object? object) => value.lookup(object);

  // Iterable methods

  /// Returns whether [test] returns true for any element.
  bool any(bool Function(E element) test) => value.any(test);

  /// Returns whether [test] returns true for every element.
  bool every(bool Function(E element) test) => value.every(test);

  /// Returns a new iterable with elements that satisfy [test].
  Iterable<E> where(bool Function(E element) test) => value.where(test);

  /// Returns a new iterable with elements of type [T].
  Iterable<T> whereType<T>() => value.whereType<T>();

  /// Applies [f] to each element.
  void forEach(void Function(E element) f) => value.forEach(f);

  /// Returns a new iterable with the results of calling [f] on each element.
  Iterable<T> mapElements<T>(T Function(E e) f) => value.map(f);

  /// Reduces a collection to a single value.
  E reduce(E Function(E value, E element) combine) => value.reduce(combine);

  /// Reduces a collection to a single value with an initial value.
  T fold<T>(T initialValue, T Function(T previousValue, E element) combine) =>
      value.fold(initialValue, combine);

  /// Joins the string representation of elements with [separator].
  String join([String separator = ""]) => value.join(separator);

  /// Returns the element at [index].
  E elementAt(int index) => value.elementAt(index);

  /// Returns a new set containing all elements of type [R].
  Set<R> cast<R>() => value.cast<R>();

  /// Returns the first element matching [test], or [orElse] if none match.
  E firstWhere(bool Function(E element) test, {E Function()? orElse}) =>
      value.firstWhere(test, orElse: orElse);

  /// Returns the last element matching [test], or [orElse] if none match.
  E lastWhere(bool Function(E element) test, {E Function()? orElse}) =>
      value.lastWhere(test, orElse: orElse);

  /// Returns the single element matching [test], or [orElse] if none match.
  E singleWhere(bool Function(E element) test, {E Function()? orElse}) =>
      value.singleWhere(test, orElse: orElse);

  /// Returns the first [count] elements.
  Iterable<E> take(int count) => value.take(count);

  /// Returns elements while [test] returns true.
  Iterable<E> takeWhile(bool Function(E value) test) => value.takeWhile(test);

  /// Skips the first [count] elements.
  Iterable<E> skip(int count) => value.skip(count);

  /// Skips elements while [test] returns true.
  Iterable<E> skipWhile(bool Function(E value) test) => value.skipWhile(test);

  /// Expands each element to an iterable and flattens the result.
  Iterable<T> expand<T>(Iterable<T> Function(E element) f) => value.expand(f);

  /// Returns a new iterable with [other] following this one.
  Iterable<E> followedBy(Iterable<E> other) => value.followedBy(other);
}

/// Extension to make Map reactive
extension MapExtension<K, V> on Map<K, V> {
  /// Returns a reactive version of this map
  RxMap<K, V> get obs => RxMap<K, V>(this);
}

/// Extension to make Set reactive
extension SetExtension<E> on Set<E> {
  /// Returns a reactive version of this set
  RxSet<E> get obs => RxSet<E>(this);
}
