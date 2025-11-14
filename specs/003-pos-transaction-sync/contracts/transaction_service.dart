/// Transaction Service Contract
/// Defines the interface for POS transaction operations
/// Supports both online and offline modes with automatic synchronization

import 'package:arkpos/models/transaction.dart';
import 'package:arkpos/models/payment.dart';
import 'package:arkpos/models/inventory.dart';
import 'package:arkpos/models/user.dart';
import 'package:arkpos/core/result.dart';

/// Abstract interface for transaction processing service
abstract class TransactionService {
  /// Create a new transaction
  /// Returns Result containing transaction or error
  Future<Result<Transaction>> createTransaction({
    required String branchId,
    required String cashierId,
    String? shiftId,
    String? customerId,
    TransactionType type = TransactionType.sale,
  });

  /// Add item to existing transaction
  Future<Result<TransactionItem>> addItemToTransaction({
    required String transactionId,
    required String productId,
    required double quantity,
    double? customPrice,
    String? notes,
  });

  /// Remove item from transaction
  Future<Result<void>> removeItemFromTransaction({
    required String transactionId,
    required String itemId,
  });

  /// Update item quantity
  Future<Result<TransactionItem>> updateItemQuantity({
    required String transactionId,
    required String itemId,
    required double quantity,
  });

  /// Apply discount to transaction
  Future<Result<void>> applyDiscount({
    required String transactionId,
    required DiscountModel discount,
  });

  /// Add payment to transaction
  Future<Result<Payment>> addPayment({
    required String transactionId,
    required PaymentType paymentType,
    required double amount,
    Map<String, dynamic>? paymentDetails,
  });

  /// Complete transaction
  /// Returns Result containing completed transaction with receipt
  Future<Result<TransactionWithReceipt>> completeTransaction({
    required String transactionId,
    Map<String, dynamic>? metadata,
  });

  /// Void/Cancel transaction
  Future<Result<void>> voidTransaction({
    required String transactionId,
    required String reason,
    String? approvedBy,
  });

  /// Process refund for transaction
  Future<Result<Transaction>> processRefund({
    required String originalTransactionId,
    required List<RefundItem> refundItems,
    required String reason,
    RefundType refundType = RefundType.full,
  });

  /// Get transaction by ID
  Future<Result<Transaction>> getTransaction(String transactionId);

  /// Get transactions for date range
  Future<Result<List<Transaction>>> getTransactionsByDateRange({
    required String branchId,
    required DateTime startDate,
    required DateTime endDate,
    String? cashierId,
    TransactionStatus? status,
    int limit = 100,
    int offset = 0,
  });

  /// Search transactions
  Future<Result<List<Transaction>>> searchTransactions({
    required String branchId,
    required String query,
    TransactionSearchField searchField = TransactionSearchField.receiptNumber,
    int limit = 50,
  });

  /// Get transaction summary for dashboard
  Future<Result<TransactionSummary>> getTransactionSummary({
    required String branchId,
    required DateTime date,
    String? cashierId,
  });

  /// Validate transaction before completion
  Future<Result<TransactionValidation>> validateTransaction(String transactionId);

  /// Check if user has permission for transaction operation
  Future<bool> hasPermission({
    required String userId,
    required TransactionPermission permission,
    String? branchId,
  });
}

/// Repository pattern for transaction data persistence
abstract class TransactionRepository {
  /// Save transaction to local database
  Future<void> saveTransaction(Transaction transaction);

  /// Update transaction in local database
  Future<void> updateTransaction(Transaction transaction);

  /// Get transaction from local database
  Future<Transaction?> getTransactionLocal(String transactionId);

  /// Get transactions from local database
  Future<List<Transaction>> getTransactionsLocal({
    String? branchId,
    DateTime? startDate,
    DateTime? endDate,
    TransactionStatus? status,
    int limit = 100,
    int offset = 0,
  });

  /// Delete transaction from local database
  Future<void> deleteTransaction(String transactionId);

  /// Get pending transactions for sync
  Future<List<Transaction>> getPendingTransactions();

  /// Mark transaction as synced
  Future<void> markTransactionSynced(String transactionId);

  /// Get transaction conflicts
  Future<List<TransactionConflict>> getTransactionConflicts();

  /// Resolve transaction conflict
  Future<void> resolveTransactionConflict(
    String transactionId,
    TransactionResolution resolution,
  );
}

/// Synchronization service for transaction data
abstract class TransactionSyncService {
  /// Sync pending transactions to server
  Future<SyncResult> syncTransactions();

  /// Sync transactions from server
  Future<SyncResult> downloadTransactions({
    required String branchId,
    DateTime? lastSyncTime,
  });

  /// Handle transaction conflicts
  Future<ConflictResolution> resolveTransactionConflict({
    required Transaction localTransaction,
    required Transaction serverTransaction,
    ConflictStrategy strategy = ConflictStrategy.manual,
  });

  /// Get sync status
  Future<SyncStatus> getSyncStatus();

  /// Force full sync
  Future<SyncResult> forceFullSync();

  /// Enable/disable auto-sync
  void setAutoSync(bool enabled);
}

/// Event stream for real-time transaction updates
abstract class TransactionEventService {
  /// Stream of transaction updates
  Stream<TransactionEvent> get transactionEvents;

  /// Stream of sync status updates
  Stream<SyncEvent> get syncEvents;

  /// Stream of inventory updates
  Stream<InventoryEvent> get inventoryEvents;

  /// Subscribe to transaction events for branch
  Stream<TransactionEvent> subscribeToBranchEvents(String branchId);

  /// Subscribe to cashier events
  Stream<TransactionEvent> subscribeToCashierEvents(String cashierId);
}

/// Batch operations for bulk processing
abstract class TransactionBatchService {
  /// Process multiple transactions in batch
  Future<Result<List<Transaction>>> processBatchTransactions({
    required List<TransactionRequest> requests,
    bool stopOnFirstError = false,
  });

  /// Bulk refund transactions
  Future<Result<List<Transaction>>> bulkRefund({
    required List<String> transactionIds,
    required String reason,
  });

  /// Bulk update transaction metadata
  Future<Result<void>> bulkUpdateMetadata({
    required List<String> transactionIds,
    required Map<String, dynamic> metadata,
  });

  /// Export transactions to various formats
  Future<Result<ExportResult>> exportTransactions({
    required List<String> transactionIds,
    required ExportFormat format,
    Map<String, dynamic>? exportOptions,
  });
}

/// Offline queue management
abstract class OfflineQueueService {
  /// Add item to offline queue
  Future<void> addToQueue({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> data,
    int priority = 0,
    String? dependsOn,
  });

  /// Get pending items from queue
  Future<List<QueueItem>> getPendingItems({int? limit});

  /// Mark item as completed
  Future<void> markCompleted(String queueItemId);

  /// Mark item as failed
  Future<void> markFailed({
    required String queueItemId,
    required String error,
    int retryCount = 0,
  });

  /// Get queue statistics
  Future<QueueStatistics> getQueueStatistics();

  /// Clear queue
  Future<void> clearQueue({QueueItemStatus? status});

  /// Pause/resume queue processing
  void setQueueProcessing(bool enabled);
}

/// Payment processing service interface
abstract class PaymentService {
  /// Process payment
  Future<Result<PaymentResult>> processPayment({
    required String transactionId,
    required PaymentType paymentType,
    required double amount,
    Map<String, dynamic>? paymentDetails,
  });

  /// Refund payment
  Future<Result<RefundResult>> refundPayment({
    required String paymentId,
    required double amount,
    String? reason,
  });

  /// Void payment
  Future<Result<void>> voidPayment({
    required String paymentId,
    required String reason,
  });

  /// Get payment status
  Future<Result<PaymentStatus>> getPaymentStatus(String paymentId);

  /// Validate payment method
  Future<Result<PaymentValidation>> validatePaymentMethod({
    required PaymentType paymentType,
    Map<String, dynamic>? paymentDetails,
  });

  /// Get supported payment methods
  Future<List<PaymentMethod>> getSupportedPaymentMethods();

  /// Open cash drawer
  Future<Result<void>> openCashDrawer({
    required String cashDrawerId,
    required String userId,
    String? reason,
  });
}

/// Transaction analytics and reporting
abstract class TransactionAnalyticsService {
  /// Get sales analytics for period
  Future<Result<SalesAnalytics>> getSalesAnalytics({
    required String branchId,
    required DateTime startDate,
    required DateTime endDate,
    String? cashierId,
    List<String>? productIds,
  });

  /// Get payment analytics
  Future<Result<PaymentAnalytics>> getPaymentAnalytics({
    required String branchId,
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Get product sales analytics
  Future<Result<ProductSalesAnalytics>> getProductSalesAnalytics({
    required String branchId,
    required DateTime startDate,
    required DateTime endDate,
    int? limit,
  });

  /// Get cashier performance analytics
  Future<Result<CashierAnalytics>> getCashierAnalytics({
    required String branchId,
    required DateTime startDate,
    required DateTime endDate,
    String? cashierId,
  });

  /// Generate daily report
  Future<Result<DailyReport>> generateDailyReport({
    required String branchId,
    required DateTime date,
  });

  /// Generate custom report
  Future<Result<CustomReport>> generateCustomReport({
    required ReportDefinition definition,
    required Map<String, dynamic> parameters,
  });
}

/// Configuration service for transaction settings
abstract class TransactionConfigService {
  /// Get transaction configuration
  Future<TransactionConfig> getConfig({String? branchId});

  /// Update transaction configuration
  Future<Result<void>> updateConfig({
    required TransactionConfig config,
    String? branchId,
  });

  /// Get tax configuration
  Future<TaxConfig> getTaxConfig({String? branchId});

  /// Get discount rules
  Future<List<DiscountRule>> getDiscountRules({String? branchId});

  /// Validate discount code
  Future<Result<DiscountValidation>> validateDiscountCode({
    required String code,
    required CartModel cart,
    String? customerId,
  });

  /// Get receipt configuration
  Future<ReceiptConfig> getReceiptConfig({String? branchId});
}

/// Result types for transaction operations
class TransactionResult<T> {
  final bool success;
  final T? data;
  final String? error;
  final TransactionErrorType? errorType;
  final int? errorCode;
  final Map<String, dynamic>? metadata;

  const TransactionResult({
    required this.success,
    this.data,
    this.error,
    this.errorType,
    this.errorCode,
    this.metadata,
  });

  factory TransactionResult.success(T data, {Map<String, dynamic>? metadata}) {
    return TransactionResult(
      success: true,
      data: data,
      metadata: metadata,
    );
  }

  factory TransactionResult.failure({
    required String error,
    TransactionErrorType? errorType,
    int? errorCode,
    Map<String, dynamic>? metadata,
  }) {
    return TransactionResult(
      success: false,
      error: error,
      errorType: errorType,
      errorCode: errorCode,
      metadata: metadata,
    );
  }
}

/// Enums for transaction operations
enum TransactionType {
  sale,
  return_,
  exchange,
  void_,
  refund,
}

enum TransactionStatus {
  pending,
  inProgress,
  completed,
  cancelled,
  refunded,
  voided,
}

enum PaymentType {
  cash,
  creditCard,
  debitCard,
  mobilePayment,
  giftCard,
  storeCredit,
  check,
  external,
}

enum TransactionPermission {
  create,
  read,
  update,
  delete,
  refund,
  void_,
  discount,
  override,
  viewReports,
  manageSettings,
}

enum TransactionSearchField {
  receiptNumber,
  customerId,
  productId,
  cashierId,
  date,
  amount,
}

enum ConflictStrategy {
  clientWins,
  serverWins,
  manualMerge,
  autoMerge,
}

enum QueueItemStatus {
  queued,
  processing,
  completed,
  failed,
  cancelled,
}

enum ExportFormat {
  pdf,
  csv,
  excel,
  json,
  xml,
}

enum TransactionErrorType {
  validation,
  inventory,
  payment,
  permission,
  network,
  database,
  conflict,
  business,
}

/// Event types for real-time updates
enum TransactionEventType {
  created,
  updated,
  completed,
  cancelled,
  refunded,
  syncStarted,
  syncCompleted,
  syncFailed,
  inventoryUpdated,
}

enum SyncEventType {
  started,
  inProgress,
  completed,
  failed,
  conflict,
  paused,
  resumed,
}

enum InventoryEventType {
  stockUpdated,
  lowStock,
  outOfStock,
  adjustment,
  transfer,
  received,
}

/// Value objects and models
class TransactionValidation {
  final bool isValid;
  final List<ValidationError> errors;
  final List<ValidationWarning> warnings;

  const TransactionValidation({
    required this.isValid,
    required this.errors,
    required this.warnings,
  });
}

class ValidationError {
  final String field;
  final String message;
  final ValidationErrorCode code;

  const ValidationError({
    required this.field,
    required this.message,
    required this.code,
  });
}

class ValidationWarning {
  final String field;
  final String message;

  const ValidationWarning({
    required this.field,
    required this.message,
  });
}

class TransactionSummary {
  final double totalSales;
  final int transactionCount;
  final double averageSale;
  final Map<PaymentType, double> paymentBreakdown;
  final int itemCount;
  final double totalTax;
  final double totalDiscount;

  const TransactionSummary({
    required this.totalSales,
    required this.transactionCount,
    required this.averageSale,
    required this.paymentBreakdown,
    required this.itemCount,
    required this.totalTax,
    required this.totalDiscount,
  });
}

class SyncResult {
  final bool success;
  final int itemsProcessed;
  final int itemsSuccessful;
  final int itemsFailed;
  final String? error;
  final Duration duration;
  final DateTime timestamp;

  const SyncResult({
    required this.success,
    required this.itemsProcessed,
    required this.itemsSuccessful,
    required this.itemsFailed,
    this.error,
    required this.duration,
    required this.timestamp,
  });
}

class SyncStatus {
  final bool isOnline;
  final bool isSyncing;
  final int pendingItems;
  final DateTime? lastSyncAt;
  final DateTime? nextSyncAt;
  final String? lastError;
  final double syncProgress;

  const SyncStatus({
    required this.isOnline,
    required this.isSyncing,
    required this.pendingItems,
    this.lastSyncAt,
    this.nextSyncAt,
    this.lastError,
    required this.syncProgress,
  });
}