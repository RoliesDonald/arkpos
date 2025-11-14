import 'package:flutter/foundation.dart';

/// Application-wide constants
class AppConstants {
  AppConstants._();

  static const String appName = 'ARKPOS Mobile';
  static const String appVersion = '1.0.0';

  // Environment
  static const String development = 'development';
  static const String staging = 'staging';
  static const String production = 'production';

  // Database
  static const String dbName = 'arkpos_local.db';
  static const int dbVersion = 1;

  // Cache TTL in seconds
  static const int cacheTtl = 3600;

  // Performance
  static const int maxConcurrentTransactions = 100;
  static const int syncBatchSize = 50;
  static const int apiTimeoutMs = 30000;
  static const int apiRetryCount = 3;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 8.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Retry Logic
  static const Duration shortRetryDelay = Duration(seconds: 1);
  static const Duration mediumRetryDelay = Duration(seconds: 5);
  static const Duration longRetryDelay = Duration(seconds: 30);

  // Transaction Limits
  static const double maxTransactionAmount = 99999.99;
  static const int maxTransactionItems = 100;
  static const int maxBarcodeLength = 50;

  // Barcode Prefixes (for different types)
  static const String productBarcodePrefix = 'P';
  static const String customerBarcodePrefix = 'C';
  static const String couponBarcodePrefix = 'CP';

  // Receipt Configuration
  static const int receiptMaxCharsPerLine = 42;
  static const int receiptMaxLines = 50;

  // Security
  static const int maxLoginAttempts = 3;
  static const Duration sessionTimeout = Duration(hours: 8);
  static const Duration tokenRefreshBuffer = Duration(minutes: 5);

  // Default Currency
  static const String defaultCurrency = 'USD';
  static const double defaultTaxRate = 0.08;

  // File Sizes
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const int maxLogoSizeBytes = 1024 * 1024; // 1MB

  // Supported Payment Methods
  static const List<String> supportedPaymentMethods = [
    'CASH',
    'CREDIT_CARD',
    'DEBIT_CARD',
    'MOBILE_PAYMENT',
    'GIFT_CARD',
  ];

  // Supported Currencies
  static const List<String> supportedCurrencies = [
    'USD',
    'EUR',
    'GBP',
    'CAD',
    'AUD',
  ];

  // Transaction Statuses
  static const List<String> transactionStatuses = [
    'PENDING',
    'IN_PROGRESS',
    'COMPLETED',
    'REFUNDED',
    'CANCELLED',
  ];

  // Sync Statuses
  static const List<String> syncStatuses = [
    'OFFLINE',
    'SYNCING',
    'SYNCED',
    'FAILED',
    'CONFLICT',
  ];

  // Debug Mode
  static bool get isDebugMode => kDebugMode;
  static bool get isProfileMode => kProfileMode;
  static bool get isReleaseMode => kReleaseMode;
}

/// API Endpoints and Configuration
class ApiConstants {
  ApiConstants._();

  // Development URLs
  static const String devBaseUrl = 'https://dev-api.arkpos.com/v1';
  static const String stagingBaseUrl = 'https://staging-api.arkpos.com/v1';
  static const String prodBaseUrl = 'https://api.arkpos.com/v1';

  // Endpoints
  static const String authPath = '/auth';
  static const String loginPath = '/auth/login';
  static const String refreshTokenPath = '/auth/refresh';
  static const String logoutPath = '/auth/logout';

  static const String usersPath = '/users';
  static const String branchesPath = '/branches';
  static const String transactionsPath = '/transactions';
  static const String inventoryPath = '/inventory';
  static const String paymentsPath = '/payments';
  static const String syncPath = '/sync';
  static const String reportsPath = '/reports';

  // API Headers
  static const String contentTypeHeader = 'Content-Type';
  static const String acceptHeader = 'Accept';
  static const String authorizationHeader = 'Authorization';
  static const String userAgentHeader = 'User-Agent';

  static const String jsonContentType = 'application/json';
  static const String formContentType = 'application/x-www-form-urlencoded';

  // API Response Codes
  static const int successCode = 200;
  static const int createdCode = 201;
  static const int noContentCode = 204;
  static const int badRequestCode = 400;
  static const int unauthorizedCode = 401;
  static const int forbiddenCode = 403;
  static const int notFoundCode = 404;
  static const int conflictCode = 409;
  static const int unprocessableEntityCode = 422;
  static const int internalServerErrorCode = 500;
  static const int serviceUnavailableCode = 503;
}