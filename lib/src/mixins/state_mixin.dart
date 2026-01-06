import '../rx_types/rx_impl.dart';
import '../simple/controllers.dart';

/// Represents the status of an asynchronous operation
enum RxStatus {
  /// Initial state, no data loaded yet
  initial,
  
  /// Loading data
  loading,
  
  /// Data loaded successfully
  success,
  
  /// An error occurred
  error,
  
  /// Data is empty (no results)
  empty,
}

/// A mixin that provides state management for asynchronous operations.
///
/// This mixin is useful for handling loading states, errors, and empty states
/// in a consistent way across your application.
///
/// Example:
/// ```dart
/// class UserController extends GetxController with StateMixin<User> {
///   @override
///   void onInit() {
///     super.onInit();
///     fetchUser();
///   }
///
///   Future<void> fetchUser() async {
///     change(null, status: RxStatus.loading);
///     try {
///       final user = await api.getUser();
///       if (user == null) {
///         change(null, status: RxStatus.empty);
///       } else {
///         change(user, status: RxStatus.success);
///       }
///     } catch (e) {
///       change(null, status: RxStatus.error, message: e.toString());
///     }
///   }
/// }
///
/// // In your widget:
/// controller.obx(
///   (user) => Text('Hello, ${user.name}!'),
///   onLoading: CircularProgressIndicator(),
///   onError: (error) => Text('Error: $error'),
///   onEmpty: Text('No user found'),
/// )
/// ```
mixin StateMixin<T> on GetxController {
  final _status = Rx<RxStatus>(RxStatus.initial);
  final Rxn<T> _data = Rxn<T>();
  final Rxn<String> _errorMessage = Rxn<String>();

  /// The current status of the state
  RxStatus get status => _status.value;

  /// The current data
  T? get state => _data.value;

  /// The current error message (if any)
  String? get errorMessage => _errorMessage.value;

  /// Whether the state is in initial status
  bool get isInitial => status == RxStatus.initial;

  /// Whether the state is loading
  bool get isLoading => status == RxStatus.loading;

  /// Whether the state is successful
  bool get isSuccess => status == RxStatus.success;

  /// Whether the state has an error
  bool get isError => status == RxStatus.error;

  /// Whether the state is empty
  bool get isEmpty => status == RxStatus.empty;

  /// Updates the state with new data and/or status.
  ///
  /// Example:
  /// ```dart
  /// // Set loading
  /// change(null, status: RxStatus.loading);
  ///
  /// // Set success with data
  /// change(userData, status: RxStatus.success);
  ///
  /// // Set error
  /// change(null, status: RxStatus.error, message: 'Failed to load');
  /// ```
  void change(T? newState, {RxStatus? status, String? message}) {
    if (status != null) {
      _status.value = status;
    }
    if (message != null) {
      _errorMessage.value = message;
    }
    _data.value = newState;
  }

  /// Sets the state to loading
  void setLoading() {
    change(null, status: RxStatus.loading);
  }

  /// Sets the state to success with data
  void setSuccess(T data) {
    change(data, status: RxStatus.success);
  }

  /// Sets the state to error with an optional message
  void setError([String? message]) {
    change(null, status: RxStatus.error, message: message);
  }

  /// Sets the state to empty
  void setEmpty() {
    change(null, status: RxStatus.empty);
  }

  /// Appends a new value to the current state (for lists)
  /// This is useful for pagination
  void append(T Function() builder) {
    change(builder(), status: RxStatus.success);
  }

  /// Executes a future and automatically manages the state
  ///
  /// Example:
  /// ```dart
  /// await futurize(() async {
  ///   return await api.getUser();
  /// });
  /// ```
  Future<T?> futurize(
    Future<T?> Function() body, {
    String? errorMessage,
    bool useEmpty = true,
  }) async {
    change(null, status: RxStatus.loading);
    try {
      final result = await body();
      if (result == null && useEmpty) {
        change(null, status: RxStatus.empty);
      } else {
        change(result, status: RxStatus.success);
      }
      return result;
    } catch (e) {
      change(null, status: RxStatus.error, message: errorMessage ?? e.toString());
      return null;
    }
  }
}

/// Extension for building UI based on StateMixin state
extension StateMixinBuilder<T> on StateMixin<T> {
  /// Builds a widget based on the current state.
  ///
  /// This is a convenience method for handling all possible states
  /// in a clean and declarative way.
  ///
  /// Example:
  /// ```dart
  /// controller.obx(
  ///   (data) => ListView.builder(
  ///     itemCount: data.length,
  ///     itemBuilder: (_, i) => Text(data[i].name),
  ///   ),
  ///   onLoading: CircularProgressIndicator(),
  ///   onError: (error) => Text('Error: $error'),
  ///   onEmpty: Text('No items found'),
  /// )
  /// ```
  R obx<R>(
    R Function(T data) onSuccess, {
    R Function()? onLoading,
    R Function(String? error)? onError,
    R Function()? onEmpty,
    R Function()? onInitial,
  }) {
    switch (status) {
      case RxStatus.initial:
        if (onInitial != null) return onInitial();
        if (onLoading != null) return onLoading();
        if (state != null) return onSuccess(state as T);
        throw StateError('No handler for initial state and no data available');
        
      case RxStatus.loading:
        if (onLoading != null) return onLoading();
        if (state != null) return onSuccess(state as T);
        throw StateError('No handler for loading state and no data available');
        
      case RxStatus.success:
        return onSuccess(state as T);
        
      case RxStatus.error:
        if (onError != null) return onError(errorMessage);
        throw StateError('No handler for error state: $errorMessage');
        
      case RxStatus.empty:
        if (onEmpty != null) return onEmpty();
        if (onError != null) return onError('No data');
        throw StateError('No handler for empty state');
    }
  }
}

