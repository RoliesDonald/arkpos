import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';
import '../constants/app_constants.dart';
import '../result.dart';

part 'dio_client.g.dart';

/// HTTP Client wrapper using Dio
/// Provides centralized API communication with error handling and retry logic
class DioClient {
  late Dio _dio;
  final String baseUrl;
  final Duration timeout;
  final int retryCount;

  DioClient({
    required this.baseUrl,
    this.timeout = const Duration(milliseconds: ApiConstants.apiTimeoutMs),
    this.retryCount = ApiConstants.apiRetryCount,
  }) {
    _initializeDio();
  }

  /// Initialize Dio with default configuration
  void _initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: timeout,
      receiveTimeout: timeout,
      sendTimeout: timeout,
      headers: {
        ApiConstants.contentTypeHeader: ApiConstants.jsonContentType,
        ApiConstants.acceptHeader: ApiConstants.jsonContentType,
        ApiConstants.userAgentHeader: 'ARKPOS-Mobile/$AppConstants.appVersion',
      },
    ));

    _setupInterceptors();
  }

  /// Setup Dio interceptors for logging, retry, and error handling
  void _setupInterceptors() {
    // Logging interceptor for debugging
    _dio.interceptors.add(
      LogInterceptor(
        request: AppConstants.isDebugMode,
        requestHeader: AppConstants.isDebugMode,
        requestBody: AppConstants.isDebugMode,
        responseHeader: AppConstants.isDebugMode,
        responseBody: AppConstants.isDebugMode,
        error: AppConstants.isDebugMode,
        logPrint: (object) {
          if (AppConstants.isDebugMode) {
            print(object);
          }
        },
      ),
    );

    // Retry interceptor
    _dio.interceptors.add(
      RetryInterceptor(
        dio: _dio,
        retryCount: retryCount,
        retries: retryCount,
        retryDelays: [
          AppConstants.shortRetryDelay,
          AppConstants.mediumRetryDelay,
          AppConstants.longRetryDelay,
        ],
      ),
    );

    // Custom error handling interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          final processedError = _processError(error);
          handler.reject(processedError);
        },
      ),
    );
  }

  /// Process and categorize Dio errors
  DioError _processError(DioError error) {
    switch (error.type) {
      case DioErrorType.connectionTimeout:
      case DioErrorType.sendTimeout:
      case DioErrorType.receiveTimeout:
        return error.copyWith(
          error: AppErrors.networkTimeout,
        );

      case DioErrorType.connectionError:
        return error.copyWith(
          error: AppErrors.noNetworkConnection,
        );

      case DioErrorType.badResponse:
        return _handleBadResponse(error);

      case DioErrorType.cancel:
        return error;

      default:
        return error.copyWith(
          error: AppError(
            code: ErrorCodes.networkError,
            message: 'Unknown network error occurred',
            details: error.toString(),
          ),
        );
    }
  }

  /// Handle bad HTTP responses
  DioError _handleBadResponse(DioError error) {
    final statusCode = error.response?.statusCode;
    final response = error.response?.data;

    String errorCode = ErrorCodes.unknownError;
    String errorMessage = 'Request failed';

    if (response is Map<String, dynamic>) {
      errorCode = response['code']?.toString() ?? ErrorCodes.unknownError;
      errorMessage = response['message']?.toString() ?? 'Request failed';
    }

    switch (statusCode) {
      case ApiConstants.unauthorizedCode:
        return error.copyWith(
          error: AppError(
            code: ErrorCodes.authenticationError,
            message: 'Authentication required',
            details: response,
          ),
        );

      case ApiConstants.forbiddenCode:
        return error.copyWith(
          error: AppError(
            code: ErrorCodes.authorizationError,
            message: 'Access denied',
            details: response,
          ),
        );

      case ApiConstants.badRequestCode:
      case ApiConstants.unprocessableEntityCode:
        return error.copyWith(
          error: AppError(
            code: ErrorCodes.validationError,
            message: errorMessage,
            details: response,
          ),
        );

      case ApiConstants.conflictCode:
        return error.copyWith(
          error: AppError(
            code: ErrorCodes.syncError,
            message: 'Data conflict detected',
            details: response,
          ),
        );

      case ApiConstants.serviceUnavailableCode:
        return error.copyWith(
          error: AppError(
            code: ErrorCodes.networkError,
            message: 'Service unavailable',
            details: response,
          ),
        );

      default:
        return error.copyWith(
          error: AppError(
            code: errorCode,
            message: errorMessage,
            details: response,
          ),
        );
    }
  }

  /// Set authentication token
  void setAuthToken(String token) {
    _dio.options.headers[ApiConstants.authorizationHeader] = 'Bearer $token';
  }

  /// Remove authentication token
  void removeAuthToken() {
    _dio.options.headers.remove(ApiConstants.authorizationHeader);
  }

  /// Set branch ID for multi-tenant support
  void setBranchId(String branchId) {
    _dio.options.headers['X-Branch-ID'] = branchId;
  }

  /// Remove branch ID
  void removeBranchId() {
    _dio.options.headers.remove('X-Branch-ID');
  }

  /// GET request
  Future<Result<T, AppError>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return Result.success(response.data as T);
    } catch (e) {
      final error = e is DioError ? e.error as AppError : AppError(
        code: ErrorCodes.networkError,
        message: e.toString(),
      );
      return Result.failure(error);
    }
  }

  /// POST request
  Future<Result<T, AppError>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return Result.success(response.data as T);
    } catch (e) {
      final error = e is DioError ? e.error as AppError : AppError(
        code: ErrorCodes.networkError,
        message: e.toString(),
      );
      return Result.failure(error);
    }
  }

  /// PUT request
  Future<Result<T, AppError>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return Result.success(response.data as T);
    } catch (e) {
      final error = e is DioError ? e.error as AppError : AppError(
        code: ErrorCodes.networkError,
        message: e.toString(),
      );
      return Result.failure(error);
    }
  }

  /// PATCH request
  Future<Result<T, AppError>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return Result.success(response.data as T);
    } catch (e) {
      final error = e is DioError ? e.error as AppError : AppError(
        code: ErrorCodes.networkError,
        message: e.toString(),
      );
      return Result.failure(error);
    }
  }

  /// DELETE request
  Future<Result<T, AppError>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return Result.success(response.data as T);
    } catch (e) {
      final error = e is DioError ? e.error as AppError : AppError(
        code: ErrorCodes.networkError,
        message: e.toString(),
      );
      return Result.failure(error);
    }
  }

  /// Upload file
  Future<Result<T, AppError>> upload<T>(
    String path,
    File file, {
    Map<String, dynamic>? data,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final fileName = file.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
        ...?data,
      });

      final response = await _dio.post<T>(
        path,
        data: formData,
        onSendProgress: onSendProgress,
      );
      return Result.success(response.data as T);
    } catch (e) {
      final error = e is DioError ? e.error as AppError : AppError(
        code: ErrorCodes.networkError,
        message: e.toString(),
      );
      return Result.failure(error);
    }
  }

  /// Download file
  Future<Result<File, AppError>> download(
    String url,
    String savePath, {
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.download(
        url,
        savePath,
        onReceiveProgress: onReceiveProgress,
      );

      if (response.statusCode == ApiConstants.successCode) {
        final file = File(savePath);
        return Result.success(file);
      } else {
        return Result.failure(AppError(
          code: ErrorCodes.networkError,
          message: 'Download failed with status ${response.statusCode}',
        ));
      }
    } catch (e) {
      final error = e is DioError ? e.error as AppError : AppError(
        code: ErrorCodes.networkError,
        message: e.toString(),
      );
      return Result.failure(error);
    }
  }

  /// Check if API is reachable
  Future<bool> checkApiHealth() async {
    try {
      final response = await _dio.get('/health');
      return response.statusCode == ApiConstants.successCode;
    } catch (e) {
      return false;
    }
  }

  /// Get current Dio instance for advanced usage
  Dio get dio => _dio;

  /// Dispose the client
  void dispose() {
    _dio.close();
  }
}

/// Retry interceptor for Dio
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int retryCount;
  final List<Duration> retryDelays;

  RetryInterceptor({
    required this.dio,
    required this.retryCount,
    required this.retries,
    required this.retryDelays,
  });

  @override
  void onError(DioError err, ErrorInterceptorHandler handler) async {
    final extra = err.requestOptions.extra;
    final retryCount = extra['retryCount'] ?? 0;

    if (_shouldRetry(err) && retryCount < this.retryCount) {
      final delay = retryDelays[retryCount.clamp(0, retryDelays.length - 1)];

      // Increment retry count
      extra['retryCount'] = retryCount + 1;

      print('Retrying request (${retryCount + 1}/$retries) after ${delay.inSeconds}s...');

      await Future.delayed(delay);

      try {
        final response = await dio.fetch(err.requestOptions);
        handler.resolve(response);
        return;
      } catch (e) {
        // Retry failed, continue with error handling
      }
    }

    super.onError(err, handler);
  }

  bool _shouldRetry(DioError err) {
    switch (err.type) {
      case DioErrorType.connectionTimeout:
      case DioErrorType.sendTimeout:
      case DioErrorType.receiveTimeout:
      case DioErrorType.connectionError:
        return true;

      case DioErrorType.badResponse:
        final statusCode = err.response?.statusCode;
        return statusCode != null && _isRetryableStatusCode(statusCode);

      default:
        return false;
    }
  }

  bool _isRetryableStatusCode(int statusCode) {
    return statusCode >= 500 ||
           statusCode == ApiConstants.serviceUnavailableCode ||
           statusCode == 429; // Too Many Requests
  }
}

/// JSON serialization for API responses
@JsonSerializable()
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final String? code;
  final dynamic details;

  const ApiResponse({
    required this.success,
    this.data,
    this.error,
    this.code,
    this.details,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$ApiResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$ApiResponseToJson(this, toJsonT);
}

/// Paginated response wrapper
@JsonSerializable()
class PaginatedResponse<T> {
  final List<T> data;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  const PaginatedResponse({
    required this.data,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$PaginatedResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$PaginatedResponseToJson(this, toJsonT);
}