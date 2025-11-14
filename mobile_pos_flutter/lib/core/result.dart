/// Result wrapper for error handling
/// This provides a functional approach to handling operations that can fail
///
/// Usage:
/// ```dart
/// Result<String, Error> getResult = await someOperation();
///
/// getResult.fold(
///   (error) => print('Error: $error'),
///   (success) => print('Success: $success'),
/// );
/// ```

abstract class Result<T, E> {
  const Result();

  /// Creates a success result
  factory Result.success(T value) = Success<T, E>;

  /// Creates a failure result
  factory Result.failure(E error) = Failure<T, E>;

  /// Creates a result from a function that may throw
  factory Result.tryCatch(T Function() function, E Function(Object) onError) {
    try {
      return Result.success(function());
    } catch (e) {
      return Result.failure(onError(e));
    }
  }

  /// Creates a result from an async function that may throw
  static Future<Result<T, E>> tryCatchAsync<T, E>(
    Future<T> Function() function,
    E Function(Object) onError,
  ) async {
    try {
      return Result.success(await function());
    } catch (e) {
      return Result.failure(onError(e));
    }
  }

  /// Pattern matching - fold over the result
  R fold<R>(R Function(E error) onFailure, R Function(T value) onSuccess);

  /// Map the success value
  Result<R, E> map<R>(R Function(T value) mapper);

  /// Map the error value
  Result<T, R> mapError<R>(R Function(E error) mapper);

  /// Flat map the success value
  Result<R, E> flatMap<R>(Result<R, E> Function(T value) mapper);

  /// Chain operations
  Result<T, E> andThen(Result Function(T value) next) {
    return flatMap((value) => next(value));
  }

  /// Get success value or null
  T? get successValue {
    return fold((_) => null, (value) => value);
  }

  /// Get error value or null
  E? get errorValue {
    return fold((error) => error, (_) => null);
  }

  /// Check if result is success
  bool get isSuccess => this is Success<T, E>;

  /// Check if result is failure
  bool get isFailure => this is Failure<T, E>;

  /// Transform result to nullable
  T? get orNull => successValue;

  /// Get value or throw error
  T get valueOrThrow {
    return fold(
      (error) => throw Exception('Result is failure: $error'),
      (value) => value,
    );
  }

  /// Get value or default
  T getOrElse(T defaultValue) {
    return fold((_) => defaultValue, (value) => value);
  }

  /// Convert to future
  Future<Result<T, E>> toFuture() async => this;

  /// Apply side effects
  Result<T, E> apply(void Function(T value) onSuccess, void Function(E error) onFailure) {
    fold(onFailure, onSuccess);
    return this;
  }

  @override
  String toString() {
    return fold(
      (error) => 'Result.failure($error)',
      (value) => 'Result.success($value)',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Result<T, E> &&
        other.isSuccess == isSuccess &&
        other.fold(
          (error) => error.toString(),
          (value) => value.toString(),
        ) ==
        fold(
          (error) => error.toString(),
          (value) => value.toString(),
        );
  }

  @override
  int get hashCode => fold(
        (error) => error.hashCode,
        (value) => value.hashCode,
      );
}

/// Success implementation of Result
class Success<T, E> extends Result<T, E> {
  final T _value;

  const Success(this._value);

  @override
  R fold<R>(R Function(E error) onFailure, R Function(T value) onSuccess) {
    return onSuccess(_value);
  }

  @override
  Result<R, E> map<R>(R Function(T value) mapper) {
    try {
      return Success(mapper(_value));
    } catch (e) {
      return Failure(e as E);
    }
  }

  @override
  Result<T, R> mapError<R>(R Function(E error) mapper) {
    // No error to map, return original success
    return Success(_value);
  }

  @override
  Result<R, E> flatMap<R>(Result<R, E> Function(T value) mapper) {
    try {
      return mapper(_value);
    } catch (e) {
      return Failure(e as E);
    }
  }
}

/// Failure implementation of Result
class Failure<T, E> extends Result<T, E> {
  final E _error;

  const Failure(this._error);

  @override
  R fold<R>(R Function(E error) onFailure, R Function(T value) onSuccess) {
    return onFailure(_error);
  }

  @override
  Result<R, E> map<R>(R Function(T value) mapper) {
    // No value to map, return original failure
    return Failure(_error);
  }

  @override
  Result<T, R> mapError<R>(R Function(E error) mapper) {
    try {
      return Failure(mapper(_error));
    } catch (e) {
      return Failure(e as E);
    }
  }

  @override
  Result<R, E> flatMap<R>(Result<R, E> Function(T value) mapper) {
    // No value to flatMap, return original failure
    return Failure(_error);
  }
}

/// Common error types for the application
class AppError {
  final String code;
  final String message;
  final dynamic details;
  final StackTrace? stackTrace;

  const AppError({
    required this.code,
    required this.message,
    this.details,
    this.stackTrace,
  });

  @override
  String toString() {
    return 'AppError(code: $code, message: $message)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppError &&
        other.code == code &&
        other.message == message;
  }

  @override
  int get hashCode => code.hashCode ^ message.hashCode;
}

/// Common error codes
class ErrorCodes {
  ErrorCodes._();

  static const String networkError = 'NETWORK_ERROR';
  static const String timeoutError = 'TIMEOUT_ERROR';
  static const String validationError = 'VALIDATION_ERROR';
  static const String authenticationError = 'AUTHENTICATION_ERROR';
  static const String authorizationError = 'AUTHORIZATION_ERROR';
  static const String databaseError = 'DATABASE_ERROR';
  static const String offlineError = 'OFFLINE_ERROR';
  static const String syncError = 'SYNC_ERROR';
  static const String paymentError = 'PAYMENT_ERROR';
  static const String inventoryError = 'INVENTORY_ERROR';
  static const String configurationError = 'CONFIGURATION_ERROR';
  static const String unknownError = 'UNKNOWN_ERROR';
}

/// Predefined error instances
class AppErrors {
  AppErrors._();

  static const AppError networkTimeout = AppError(
    code: ErrorCodes.timeoutError,
    message: 'Network request timed out',
  );

  static const AppError noNetworkConnection = AppError(
    code: ErrorCodes.networkError,
    message: 'No network connection available',
  );

  static const AppError unauthorized = AppError(
    code: ErrorCodes.authenticationError,
    message: 'User is not authenticated',
  );

  static const AppError forbidden = AppError(
    code: ErrorCodes.authorizationError,
    message: 'User does not have permission for this action',
  );

  static const AppError dataCorruption = AppError(
    code: ErrorCodes.databaseError,
    message: 'Database data corruption detected',
  );

  static AppError validation(String field, String message) {
    return AppError(
      code: ErrorCodes.validationError,
      message: 'Validation failed for $field: $message',
    );
  }

  static AppError paymentFailed(String reason) {
    return AppError(
      code: ErrorCodes.paymentError,
      message: 'Payment failed: $reason',
    );
  }

  static AppError inventoryConflict(String productId) {
    return AppError(
      code: ErrorCodes.inventoryError,
      message: 'Inventory conflict for product: $productId',
    );
  }

  static AppError syncConflict(String entityType) {
    return AppError(
      code: ErrorCodes.syncError,
      message: 'Sync conflict for $entityType',
    );
  }
}

/// Extension methods for Future with Result
extension FutureResultExtension<T> on Future<T> {
  Future<Result<T, AppError>> toResult() async {
    try {
      final value = await this;
      return Result.success(value);
    } catch (e, stackTrace) {
      final error = e is AppError
          ? e
          : AppError(
              code: ErrorCodes.unknownError,
              message: e.toString(),
              stackTrace: stackTrace,
            );
      return Result.failure(error);
    }
  }
}

/// Extension methods for Result with common operations
extension ResultExtension<T> on Result<T, AppError> {
  /// Transform success value with error handling
  Result<R, AppError> safeMap<R>(R Function(T value) mapper) {
    return mapError((error) => error);
  }

  /// Chain async operations
  Future<Result<R, AppError>> flatMapAsync<R>(
    Future<Result<R, AppError>> Function(T value) mapper,
  ) async {
    return fold(
      (error) async => Result.failure(error),
      (value) => mapper(value),
    );
  }

  /// Apply timeout to async operations
  Future<Result<T, AppError>> withTimeout(Duration timeout) async {
    if (this is Future) {
      try {
        final result = await (this as Future<Result<T, AppError>>)
            .timeout(timeout);
        return result;
      } catch (e) {
        return Result.failure(AppErrors.networkTimeout);
      }
    }
    return this;
  }
}