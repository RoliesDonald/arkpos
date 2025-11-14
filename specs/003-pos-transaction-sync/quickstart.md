# Flutter POS Transaction Module Quickstart Guide

**Feature**: 003-pos-transaction-sync
**Technology Stack**: Flutter 3.x + Riverpod 2.x + Drift + SQLite + PostgreSQL
**Target Platforms**: Android, iOS, Web, Desktop

## Overview

This quickstart guide provides a comprehensive implementation roadmap for the Flutter POS Transaction Module with offline synchronization capabilities. The module implements ARKPOS Constitution principles with RBAC security, ACID transactions, and real-time inventory management.

## Prerequisites

### Development Environment

```bash
# Flutter SDK 3.19.0 or later
flutter --version

# Dart SDK 3.3.0 or later
dart --version

# Required dependencies
flutter pub add riverpod riverpod_annotation
flutter pub add drift drift_sqflite sqlite3_flutter_libs
flutter pub add path_provider path
flutter pub add uuid json_annotation
flutter pub add connectivity_plus
flutter pub add internet_connection_checker
flutter pub add biometric_storage local_auth
flutter pub add dio http_parser
flutter pub add dev:riverpod_generator dev:build_runner dev:drift_dev
flutter pub add dev:json_serializable dev:custom_lint dev:riverpod_lint
```

### Project Structure Setup

```text
lib/
├── main.dart                          # App entry point
├── app/
│   ├── app.dart                       # Riverpod provider scope setup
│   └── router/
│       └── app_router.dart            # GoRouter configuration
├── core/
│   ├── constants/
│   │   ├── app_constants.dart         # App-wide constants
│   │   └── api_constants.dart         # API endpoints and configs
│   ├── errors/
│   │   ├── exceptions.dart            # Custom exceptions
│   │   └── failures.dart              # Failure classes
│   ├── network/
│   │   ├── dio_client.dart            # HTTP client setup
│   │   └── connectivity_service.dart  # Network monitoring
│   ├── security/
│   │   ├── encryption.dart            # Data encryption
│   │   └── secure_storage.dart        # Secure local storage
│   ├── utils/
│   │   ├── logger.dart                # Logging utility
│   │   ├── validators.dart            # Input validation
│   │   └── extensions.dart            # Dart extensions
│   └── result.dart                    # Result wrapper for error handling
├── features/
│   └── pos_transaction/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── local/
│       │   │   │   ├── app_database.dart      # Drift database
│       │   │   │   ├── transaction_dao.dart   # Transaction DAO
│       │   │   │   ├── inventory_dao.dart     # Inventory DAO
│       │   │   │   ├── sync_dao.dart          # Sync DAO
│       │   │   │   └── auth_dao.dart          # Auth DAO
│       │   │   └── remote/
│       │   │       ├── transaction_api.dart   # Transaction API
│       │   │       ├── inventory_api.dart     # Inventory API
│       │   │       ├── sync_api.dart          # Sync API
│       │   │       └── auth_api.dart          # Auth API
│       │   ├── models/
│       │   │   ├── transaction_model.dart     # Transaction entities
│       │   │   ├── inventory_model.dart       # Inventory entities
│       │   │   ├── sync_model.dart            # Sync entities
│       │   │   ├── auth_model.dart            # Auth entities
│       │   │   └── user_model.dart            # User entities
│       │   └── repositories/
│       │       ├── transaction_repository_impl.dart
│       │       ├── inventory_repository_impl.dart
│       │       ├── sync_repository_impl.dart
│       │       └── auth_repository_impl.dart
│       ├── domain/
│       │   ├── entities/                      # Business entities
│       │   ├── repositories/                  # Repository interfaces
│       │   └── usecases/                      # Business logic
│       │       ├── transaction/
│       │       │   ├── create_transaction.dart
│       │       │   ├── add_item.dart
│       │       │   ├── process_payment.dart
│       │       │   └── complete_transaction.dart
│       │       ├── inventory/
│       │       │   ├── check_stock.dart
│       │       │   ├── adjust_stock.dart
│       │       │   └── reserve_stock.dart
│       │       ├── sync/
│       │       │   ├── sync_transactions.dart
│       │       │   ├── handle_conflicts.dart
│       │       │   └── manage_queue.dart
│       │       └── auth/
│       │           ├── authenticate.dart
│       │           ├── authorize.dart
│       │           └── manage_session.dart
│       └── presentation/
│           ├── providers/
│           │   ├── transaction_provider.dart   # Riverpod providers
│           │   ├── inventory_provider.dart
│           │   ├── sync_provider.dart
│           │   └── auth_provider.dart
│           ├── pages/
│           │   ├── pos_home_page.dart         # Main POS interface
│           │   ├── transaction_page.dart      # Transaction processing
│           │   ├── payment_page.dart          # Payment processing
│           │   ├── inventory_page.dart        # Inventory management
│           │   └── sync_status_page.dart      # Sync status
│           ├── widgets/
│           │   ├── transaction/
│           │   │   ├── transaction_cart.dart
│           │   │   ├── payment_selector.dart
│           │   │   ├── receipt_preview.dart
│           │   │   └── transaction_item.dart
│           │   ├── inventory/
│           │   │   ├── product_search.dart
│           │   │   ├── stock_indicator.dart
│           │   │   └── low_stock_alert.dart
│           │   ├── sync/
│           │   │   ├── sync_progress.dart
│           │   │   ├── conflict_dialog.dart
│           │   │   └── offline_indicator.dart
│           │   └── common/
│           │       ├── loading_widget.dart
│           │       ├── error_widget.dart
│           │       ├── connectivity_banner.dart
│           │       └── permission_denied.dart
│           └── theme/
│               ├── app_theme.dart              # Material theme
│               ├── colors.dart                # App colors
│               └── text_styles.dart           # Text styles
└── shared/
    ├── widgets/
    │   ├── custom_button.dart
    │   ├── custom_input.dart
    │   ├── barcode_scanner.dart
    │   └── receipt_printer.dart
    └── services/
        ├── notification_service.dart
        ├── biometric_service.dart
        ├── printer_service.dart
        └── analytics_service.dart
```

## Database Setup

### 1. Initialize Drift Database

```dart
// lib/features/pos_transaction/data/datasources/local/app_database.dart
import 'package:drift/drift.dart';
import 'package:drift_sqflite/drift_sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Transactions,
    TransactionItems,
    Payments,
    Inventory,
    OfflineQueue,
    SyncLogs,
    Users,
    Sessions,
    InventoryMovements,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        // Create indexes for performance
        await m.createIndex(Index('transactions', 'branch_id'));
        await m.createIndex(Index('transactions', 'cashier_id'));
        await m.createIndex(Index('transactions', 'status'));
        await m.createIndex(Index('inventory', 'branch_id'));
        await m.createIndex(Index('inventory', 'product_id'));
        await m.createIndex(Index('offline_queue', 'status'));
        await m.createIndex(Index('sync_logs', 'created_at'));
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle database migrations
        if (from < 2) {
          // Add new columns or tables for version 2
        }
      },
    );
  }

  // Custom queries and business logic
  Future<List<Transaction>> getPendingTransactions() {
    return (select(transactions)
          ..where((tbl) => tbl.syncStatus.equalsValue(SyncStatus.pending))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.createdAt)]))
        .get();
  }

  Future<List<OfflineQueueItem>> getReadyToRetry() {
    return (select(offlineQueue)
          ..where((tbl) =>
                tbl.status.equalsValue(QueueStatus.failed) &
                tbl.nextRetryAt.isSmallerThanValue(DateTime.now()))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.priority)]))
        .get();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'arkpos.sqlite'));
    return DatabaseConnection(file);
  });
}
```

### 2. Riverpod Database Provider

```dart
// lib/features/pos_transaction/presentation/providers/database_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_provider.g.dart';

@riverpod
AppDatabase database(DatabaseRef ref) {
  return AppDatabase();
}

@riverpod
TransactionDao transactionDao(TransactionDaoRef ref) {
  final db = ref.watch(databaseProvider);
  return TransactionDao(db);
}

@riverpod
InventoryDao inventoryDao(InventoryDaoRef ref) {
  final db = ref.watch(databaseProvider);
  return InventoryDao(db);
}

@riverpod
SyncDao syncDao(SyncDaoRef ref) {
  final db = ref.watch(databaseProvider);
  return SyncDao(db);
}
```

## Core Implementation

### 1. Transaction Service Implementation

```dart
// lib/features/pos_transaction/data/repositories/transaction_repository_impl.dart
class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionDao _transactionDao;
  final TransactionApi _transactionApi;
  final SyncService _syncService;
  final AuthService _authService;

  TransactionRepositoryImpl(
    this._transactionDao,
    this._transactionApi,
    this._syncService,
    this._authService,
  );

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    try {
      await _transactionDao.insertTransaction(transaction);

      // Add to offline queue if not synced
      if (transaction.syncStatus == SyncStatus.pending) {
        await _syncService.addToQueue(
          entityType: 'TRANSACTION',
          entityId: transaction.id,
          operation: SyncOperation.create,
          data: transaction.toJson(),
        );
      }
    } catch (e) {
      throw TransactionException('Failed to save transaction: $e');
    }
  }

  @override
  Future<Transaction> createTransaction({
    required String branchId,
    required String cashierId,
    TransactionType type = TransactionType.sale,
  }) async {
    try {
      // Verify permissions
      final hasPermission = await _authService.hasPermission(
        userId: cashierId,
        permission: Permission.transaction.create,
        branchId: branchId,
      );

      if (!hasPermission) {
        throw UnauthorizedException('Insufficient permissions');
      }

      final transaction = Transaction(
        id: const Uuid().v4(),
        branchId: branchId,
        cashierId: cashierId,
        type: type,
        status: TransactionStatus.pending,
        syncStatus: SyncStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await saveTransaction(transaction);
      return transaction;
    } catch (e) {
      throw TransactionException('Failed to create transaction: $e');
    }
  }

  @override
  Future<void> addItemToTransaction({
    required String transactionId,
    required String productId,
    required double quantity,
    double? customPrice,
  }) async {
    try {
      final transaction = await _transactionDao.getTransactionById(transactionId);
      if (transaction == null) {
        throw NotFoundException('Transaction not found');
      }

      // Check inventory availability
      final inventory = await _inventoryDao.getInventoryByProductId(
        productId,
        transaction.branchId,
      );

      if (inventory == null || inventory.currentStock < quantity) {
        throw InsufficientStockException('Insufficient inventory');
      }

      final item = TransactionItem(
        id: const Uuid().v4(),
        transactionId: transactionId,
        productId: productId,
        quantity: quantity,
        unitPrice: customPrice ?? inventory.sellPrice,
        totalPrice: (customPrice ?? inventory.sellPrice) * quantity,
        createdAt: DateTime.now(),
      );

      await _transactionDao.insertTransactionItem(item);

      // Reserve inventory
      await _inventoryService.reserveStock(
        productId: productId,
        branchId: transaction.branchId,
        quantity: quantity,
        transactionId: transactionId,
      );
    } catch (e) {
      throw TransactionException('Failed to add item: $e');
    }
  }

  @override
  Future<TransactionWithReceipt> completeTransaction({
    required String transactionId,
  }) async {
    try {
      final transaction = await _transactionDao.getTransactionById(transactionId);
      if (transaction == null) {
        throw NotFoundException('Transaction not found');
      }

      // Validate transaction
      await _validateTransaction(transaction);

      // Process payments
      await _processPayments(transaction);

      // Update inventory
      await _updateInventoryForTransaction(transaction);

      // Update transaction status
      final completedTransaction = transaction.copyWith(
        status: TransactionStatus.completed,
        completedAt: DateTime.now(),
        syncStatus: SyncStatus.pending,
        updatedAt: DateTime.now(),
      );

      await _transactionDao.updateTransaction(completedTransaction);

      // Generate receipt
      final receipt = await _generateReceipt(completedTransaction);

      // Add to sync queue
      await _syncService.addToQueue(
        entityType: 'TRANSACTION',
        entityId: completedTransaction.id,
        operation: SyncOperation.update,
        data: completedTransaction.toJson(),
      );

      return TransactionWithReceipt(
        transaction: completedTransaction,
        receipt: receipt,
      );
    } catch (e) {
      throw TransactionException('Failed to complete transaction: $e');
    }
  }

  Future<void> _validateTransaction(Transaction transaction) async {
    // Check if transaction has items
    final items = await _transactionDao.getTransactionItems(transaction.id);
    if (items.isEmpty) {
      throw ValidationException('Transaction has no items');
    }

    // Check if total amount matches items
    final calculatedTotal = items.fold<double>(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );

    if ((calculatedTotal - transaction.totalAmount).abs() > 0.01) {
      throw ValidationException('Transaction total mismatch');
    }

    // Verify payments
    final payments = await _transactionDao.getPayments(transaction.id);
    final totalPaid = payments.fold<double>(
      0.0,
      (sum, payment) => sum + payment.amount,
    );

    if (totalPaid < transaction.totalAmount) {
      throw ValidationException('Insufficient payment');
    }
  }
}
```

### 2. Riverpod Transaction Provider

```dart
// lib/features/pos_transaction/presentation/providers/transaction_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transaction_provider.g.dart';

@riverpod
class TransactionState extends _$TransactionState {
  @override
  TransactionModel build() {
    return TransactionModel.empty();
  }

  Future<void> createTransaction({
    required String branchId,
    String? customerId,
  }) async {
    state = state.copyWith(isLoading: true);

    try {
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) {
        throw AuthException('User not authenticated');
      }

      final transaction = await ref.read(transactionRepositoryProvider).createTransaction(
        branchId: branchId,
        cashierId: currentUser.id,
        customerId: customerId,
      );

      state = TransactionModel.fromEntity(transaction);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> addItem({
    required String productId,
    required double quantity,
    double? customPrice,
  }) async {
    if (state.id == null) {
      throw StateError('No active transaction');
    }

    try {
      await ref.read(transactionRepositoryProvider).addItemToTransaction(
        transactionId: state.id!,
        productId: productId,
        quantity: quantity,
        customPrice: customPrice,
      );

      // Refresh transaction data
      await _refreshTransaction();
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> removeItem(String itemId) async {
    if (state.id == null) {
      throw StateError('No active transaction');
    }

    try {
      await ref.read(transactionRepositoryProvider).removeItemFromTransaction(
        transactionId: state.id!,
        itemId: itemId,
      );

      await _refreshTransaction();
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> addPayment({
    required PaymentType paymentType,
    required double amount,
    Map<String, dynamic>? paymentDetails,
  }) async {
    if (state.id == null) {
      throw StateError('No active transaction');
    }

    try {
      await ref.read(transactionRepositoryProvider).addPayment(
        transactionId: state.id!,
        paymentType: paymentType,
        amount: amount,
        paymentDetails: paymentDetails,
      );

      await _refreshTransaction();
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<TransactionWithReceipt> completeTransaction() async {
    if (state.id == null) {
      throw StateError('No active transaction');
    }

    state = state.copyWith(isLoading: true);

    try {
      final result = await ref.read(transactionRepositoryProvider).completeTransaction(
        transactionId: state.id!,
      );

      // Reset state after successful completion
      state = TransactionModel.empty();

      return result;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> _refreshTransaction() async {
    if (state.id == null) return;

    try {
      final refreshedTransaction = await ref.read(transactionRepositoryProvider)
          .getTransaction(state.id!);

      if (refreshedTransaction != null) {
        state = TransactionModel.fromEntity(refreshedTransaction);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = TransactionModel.empty();
  }
}

@riverpod
Stream<List<TransactionModel>> todayTransactions(TodayTransactionsRef ref) {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) return Stream.value([]);

  return ref.watch(transactionRepositoryProvider)
      .getTransactionsByDateRange(
        branchId: currentUser.currentBranchId,
        startDate: DateTime.now().copyWith(hour: 0, minute: 0, second: 0),
        endDate: DateTime.now().copyWith(hour: 23, minute: 59, second: 59),
      )
      .map((transactions) =>
          transactions.map((t) => TransactionModel.fromEntity(t)).toList());
}
```

### 3. Offline Synchronization Implementation

```dart
// lib/features/pos_transaction/data/services/sync_service_impl.dart
class SyncServiceImpl implements SyncService {
  final SyncDao _syncDao;
  final OfflineQueueService _queueService;
  final ConnectivityService _connectivityService;
  final ConflictResolutionService _conflictService;

  SyncServiceImpl(
    this._syncDao,
    this._queueService,
    this._connectivityService,
    this._conflictService,
  );

  @override
  Future<SyncResult> startSync({bool forceFullSync = false}) async {
    try {
      final isOnline = await _connectivityService.isOnline();
      if (!isOnline) {
        return SyncResult.failure(
          error: 'Device is offline',
          errorType: SyncErrorType.networkError,
        );
      }

      final pendingItems = await _queueService.getPendingItems();
      if (pendingItems.isEmpty && !forceFullSync) {
        return SyncResult.success(
          itemsProcessed: 0,
          itemsSuccessful: 0,
          itemsFailed: 0,
          duration: Duration.zero,
        );
      }

      return await _processSyncQueue(pendingItems);
    } catch (e) {
      return SyncResult.failure(
        error: 'Sync failed: $e',
        errorType: SyncErrorType.unknownError,
      );
    }
  }

  Future<SyncResult> _processSyncQueue(List<SyncQueueItem> items) async {
    final startTime = DateTime.now();
    int successful = 0;
    int failed = 0;

    // Process items in priority order
    final sortedItems = List<SyncQueueItem>.from(items)
      ..sort((a, b) => b.priority.compareTo(a.priority));

    for (final item in sortedItems) {
      try {
        await _processSyncItem(item);
        successful++;

        await _queueService.markCompleted(item.id);
      } catch (e) {
        failed++;
        await _handleSyncFailure(item, e);
      }
    }

    final duration = DateTime.now().difference(startTime);

    return SyncResult(
      success: failed == 0,
      itemsProcessed: items.length,
      itemsSuccessful: successful,
      itemsFailed: failed,
      duration: duration,
    );
  }

  Future<void> _processSyncItem(SyncQueueItem item) async {
    switch (item.entityType) {
      case 'TRANSACTION':
        await _syncTransaction(item);
        break;
      case 'INVENTORY':
        await _syncInventory(item);
        break;
      case 'PAYMENT':
        await _syncPayment(item);
        break;
      default:
        throw UnsupportedError('Unsupported entity type: ${item.entityType}');
    }
  }

  Future<void> _syncTransaction(SyncQueueItem item) async {
    final transactionData = item.data;
    final operation = item.operation;

    switch (operation) {
      case SyncOperation.create:
        await _createTransactionOnServer(transactionData);
        break;
      case SyncOperation.update:
        await _updateTransactionOnServer(transactionData);
        break;
      case SyncOperation.delete:
        await _deleteTransactionOnServer(transactionData['id']);
        break;
    }
  }

  Future<void> _handleSyncFailure(SyncQueueItem item, dynamic error) async {
    final retryCount = item.retryCount + 1;
    final maxRetries = item.maxRetries;

    if (retryCount <= maxRetries) {
      // Calculate exponential backoff
      final delay = Duration(seconds: pow(2, retryCount).toInt());
      final nextRetryAt = DateTime.now().add(delay);

      await _queueService.markFailed(
        itemId: item.id,
        error: error.toString(),
        retryCount: retryCount,
      );

      await _queueService.updateRetryTime(item.id, nextRetryAt);
    } else {
      // Max retries exceeded, mark for manual review
      await _queueService.markFailed(
        itemId: item.id,
        error: 'Max retries exceeded: $error',
        retryCount: retryCount,
      );

      // Create conflict for manual resolution
      await _conflictService.createConflict(
        entityType: item.entityType,
        entityId: item.entityId,
        conflictType: 'SYNC_FAILURE',
        localData: item.data,
        error: error.toString(),
      );
    }
  }
}
```

### 4. Authentication Service Implementation

```dart
// lib/features/pos_transaction/data/services/auth_service_impl.dart
class AuthServiceImpl implements AuthService {
  final AuthDao _authDao;
  final AuthApi _authApi;
  final TokenService _tokenService;
  final BiometricService _biometricService;

  AuthServiceImpl(
    this._authDao,
    this._authApi,
    this._tokenService,
    this._biometricService,
  );

  @override
  Future<AuthResult> authenticate({
    required String username,
    required String password,
    String? branchId,
    bool rememberMe = false,
  }) async {
    try {
      // Call authentication API
      final response = await _authApi.login(
        username: username,
        password: password,
        branchId: branchId,
      );

      if (response.success) {
        // Save tokens securely
        await _tokenService.saveTokens(response.tokens!);

        // Save user session
        final session = AuthSession(
          sessionId: response.sessionId!,
          userId: response.user!.id,
          deviceId: await _getDeviceId(),
          branchId: branchId,
          status: SessionStatus.active,
          createdAt: DateTime.now(),
          lastActivityAt: DateTime.now(),
          expiresAt: response.tokens!.accessTokenExpiry,
        );

        await _authDao.saveSession(session);

        // Cache user data
        await _authDao.cacheUser(response.user!);

        // Save credentials if remember me is enabled
        if (rememberMe) {
          await _saveCredentials(username, password);
        }

        return AuthResult(
          resultType: AuthResultType.success,
          user: response.user!,
          token: response.tokens!,
          availableBranches: response.availableBranches ?? [],
        );
      } else {
        return AuthResult(
          resultType: _mapAuthErrorType(response.errorType),
          message: response.message ?? 'Authentication failed',
          errorCode: response.errorCode,
        );
      }
    } catch (e) {
      return AuthResult(
        resultType: AuthResultType.serverError,
        message: 'Authentication error: $e',
      );
    }
  }

  @override
  Future<AuthResult> authenticateWithBiometric({
    required String userId,
    BiometricType biometricType,
  }) async {
    try {
      // Verify biometric is available
      final isAvailable = await _biometricService.isAvailable();
      if (!isAvailable) {
        return AuthResult(
          resultType: AuthResultType.serverError,
          message: 'Biometric authentication not available',
        );
      }

      // Authenticate with biometric
      final authenticated = await _biometricService.authenticate(
        reason: 'Authenticate to access POS',
      );

      if (!authenticated) {
        return AuthResult(
          resultType: AuthResultType.serverError,
          message: 'Biometric authentication failed',
        );
      }

      // Get stored biometric data
      final biometricData = await _authDao.getBiometricData(userId);
      if (biometricData == null) {
        return AuthResult(
          resultType: AuthResultType.serverError,
          message: 'Biometric data not found',
        );
      }

      // Generate tokens using biometric
      final response = await _authApi.authenticateWithBiometric(
        userId: userId,
        biometricHash: biometricData.templateHash,
      );

      if (response.success) {
        await _tokenService.saveTokens(response.tokens!);

        return AuthResult(
          resultType: AuthResultType.success,
          user: response.user!,
          token: response.tokens!,
        );
      } else {
        return AuthResult(
          resultType: AuthResultType.invalidCredentials,
          message: response.message ?? 'Biometric authentication failed',
        );
      }
    } catch (e) {
      return AuthResult(
        resultType: AuthResultType.serverError,
        message: 'Biometric authentication error: $e',
      );
    }
  }

  @override
  Future<bool> hasPermission({
    required String userId,
    required Permission permission,
    String? branchId,
    String? context,
  }) async {
    try {
      // Check cached permissions first
      final cachedPermissions = await _authDao.getCachedPermissions(userId);
      if (cachedPermissions != null) {
        return cachedPermissions.contains(permission);
      }

      // Fetch permissions from server
      final permissions = await _authApi.getUserPermissions(userId);

      // Cache permissions
      await _authDao.cachePermissions(
        userId: userId,
        permissions: permissions,
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );

      return permissions.contains(permission);
    } catch (e) {
      // Log error but deny permission by default
      return false;
    }
  }

  @override
  Future<bool> validateSession() async {
    try {
      final session = await _authDao.getCurrentSession();
      if (session == null) {
        return false;
      }

      // Check if session is expired
      if (DateTime.now().isAfter(session.expiresAt)) {
        await _authDao.deleteSession(session.sessionId);
        return false;
      }

      // Validate token with server
      final token = await _tokenService.getAccessToken();
      if (token == null) {
        return false;
      }

      final isValid = await _authApi.validateToken(token);
      if (!isValid) {
        await logout();
        return false;
      }

      // Update last activity
      await _authDao.updateSessionActivity(session.sessionId);

      return true;
    } catch (e) {
      return false;
    }
  }
}
```

## UI Implementation

### 1. Main POS Interface

```dart
// lib/features/pos_transaction/presentation/pages/pos_home_page.dart
class PosHomePage extends ConsumerWidget {
  const PosHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionState = ref.watch(transactionStateProvider);
    final connectivityState = ref.watch(connectivityProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('ARKPOS - ${currentUser?.currentBranchName ?? ''}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () => _showSyncStatus(context),
          ),
          IconButton(
            icon: const Icon(Icons.inventory),
            onPressed: () => _navigateToInventory(context),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(context, ref, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'reports',
                child: ListTile(
                  leading: Icon(Icons.analytics),
                  title: Text('Reports'),
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Settings'),
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Connectivity banner
          ConnectivityBanner(status: connectivityState),

          Expanded(
            child: Row(
              children: [
                // Product search and cart
                Expanded(
                  flex: 2,
                  child: ProductSearchAndCart(
                    transaction: transactionState,
                    onProductSelected: (product) => _addProduct(ref, product),
                    onItemRemoved: (itemId) => _removeItem(ref, itemId),
                  ),
                ),

                // Payment section
                Expanded(
                  flex: 1,
                  child: PaymentSection(
                    transaction: transactionState,
                    onPaymentAdded: (payment) => _addPayment(ref, payment),
                    onCheckout: () => _checkout(ref),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addProduct(WidgetRef ref, Product product) {
    ref.read(transactionStateProvider.notifier).addItem(
      productId: product.id,
      quantity: 1.0,
      customPrice: null,
    );
  }

  void _removeItem(WidgetRef ref, String itemId) {
    ref.read(transactionStateProvider.notifier).removeItem(itemId);
  }

  void _addPayment(WidgetRef ref, Payment payment) {
    ref.read(transactionStateProvider.notifier).addPayment(
      paymentType: payment.type,
      amount: payment.amount,
      paymentDetails: payment.details,
    );
  }

  Future<void> _checkout(WidgetRef ref) async {
    try {
      final result = await ref.read(transactionStateProvider.notifier)
          .completeTransaction();

      // Show receipt
      _showReceipt(ref.context, result.receipt);
    } catch (e) {
      _showError(ref.context, e.toString());
    }
  }

  void _showReceipt(BuildContext context, Receipt receipt) {
    showDialog(
      context: context,
      builder: (context) => ReceiptDialog(receipt: receipt),
    );
  }

  void _showError(BuildContext context, String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: Colors.red,
      ),
    );
  }
}
```

### 2. Product Search Widget

```dart
// lib/features/pos_transaction/presentation/widgets/product_search.dart
class ProductSearchAndCart extends ConsumerWidget {
  final TransactionModel transaction;
  final Function(Product) onProductSelected;
  final Function(String) onItemRemoved;

  const ProductSearchAndCart({
    super.key,
    required this.transaction,
    required this.onProductSelected,
    required this.onItemRemoved,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Search products...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (query) => ref.read(productSearchProvider.notifier)
                .search(query),
          ),
        ),

        // Product search results
        Expanded(
          flex: 1,
          child: Consumer(
            builder: (context, ref, child) {
              final searchResults = ref.watch(productSearchProvider);

              return searchResults.when(
                data: (products) => ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductTile(
                      product: product,
                      onTap: () => onProductSelected(product),
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error: $error'),
                ),
              );
            },
          ),
        ),

        const Divider(height: 1),

        // Cart
        Expanded(
          flex: 2,
          child: CartSection(
            items: transaction.items,
            onItemRemoved: onItemRemoved,
            subtotal: transaction.subtotal,
            tax: transaction.taxAmount,
            total: transaction.totalAmount,
          ),
        ),
      ],
    );
  }
}
```

## Testing

### 1. Unit Testing

```dart
// test/features/pos_transaction/domain/usecases/create_transaction_test.dart
void main() {
  late CreateTransaction usecase;
  late MockTransactionRepository mockRepository;
  late MockAuthService mockAuthService;

  setUp(() {
    mockRepository = MockTransactionRepository();
    mockAuthService = MockAuthService();
    usecase = CreateTransaction(mockRepository, mockAuthService);
  }

  const tBranchId = 'branch-123';
  const tCashierId = 'cashier-123';
  const tTransaction = Transaction(
    id: 'txn-123',
    branchId: tBranchId,
    cashierId: tCashierId,
    status: TransactionStatus.pending,
    createdAt: DateTime(2023, 1, 1),
  );

  test('should create transaction when user has permission', () async {
    // Arrange
    when(() => mockAuthService.hasPermission(
      userId: tCashierId,
      permission: Permission.transaction.create,
      branchId: tBranchId,
    )).thenAnswer((_) async => true);

    when(() => mockRepository.createTransaction(
      branchId: tBranchId,
      cashierId: tCashierId,
    )).thenAnswer((_) async => tTransaction);

    // Act
    final result = await usecase(CreateTransactionParams(
      branchId: tBranchId,
      cashierId: tCashierId,
    ));

    // Assert
    result.fold(
      (failure) => fail('Expected success'),
      (transaction) => expect(transaction, tTransaction),
    );

    verify(() => mockRepository.createTransaction(
      branchId: tBranchId,
      cashierId: tCashierId,
    )).called(1);
  });

  test('should return failure when user lacks permission', () async {
    // Arrange
    when(() => mockAuthService.hasPermission(
      userId: tCashierId,
      permission: Permission.transaction.create,
      branchId: tBranchId,
    )).thenAnswer((_) async => false);

    // Act
    final result = await usecase(CreateTransactionParams(
      branchId: tBranchId,
      cashierId: tCashierId,
    ));

    // Assert
    result.fold(
      (failure) => expect(failure, isA<UnauthorizedFailure>()),
      (transaction) => fail('Expected failure'),
    );

    verifyNever(() => mockRepository.createTransaction(
      branchId: any(named: 'branchId'),
      cashierId: any(named: 'cashierId'),
    ));
  });
}
```

### 2. Integration Testing

```dart
// integration_test/app_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('POS Transaction Flow', () {
    testWidgets('complete transaction flow', (tester) async {
      // Launch app
      app.main();
      await tester.pumpAndSettle();

      // Login
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('username_field')), 'testcashier');
      await tester.enterText(find.byKey(const Key('password_field')), 'password123');
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      // Add product to cart
      await tester.enterText(find.byKey(const Key('search_field')), 'PROD001');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Test Product'));
      await tester.pumpAndSettle();

      // Add payment
      await tester.tap(find.byKey(const Key('cash_payment_button')));
      await tester.enterText(find.byKey(const Key('payment_amount_field')), '100.00');
      await tester.tap(find.byKey(const Key('add_payment_button')));
      await tester.pumpAndSettle();

      // Complete transaction
      await tester.tap(find.byKey(const Key('checkout_button')));
      await tester.pumpAndSettle();

      // Verify receipt is shown
      expect(find.text('Receipt'), findsOneWidget);
      expect(find.text('Test Product'), findsOneWidget);
    });
  });
}
```

## Performance Optimization

### 1. Database Indexing

```sql
-- Critical indexes for POS performance
CREATE INDEX idx_transactions_branch_status ON transactions(branch_id, status);
CREATE INDEX idx_transactions_cashier_date ON transactions(cashier_id, created_at);
CREATE INDEX idx_transaction_items_transaction ON transaction_items(transaction_id);
CREATE INDEX idx_transaction_items_product ON transaction_items(product_id);
CREATE INDEX idx_inventory_branch_product ON inventory(branch_id, product_id);
CREATE INDEX idx_offline_queue_status_priority ON offline_queue(status, priority);
CREATE INDEX idx_sync_logs_date ON sync_logs(created_at);
```

### 2. Caching Strategy

```dart
// lib/core/cache/app_cache.dart
class AppCache {
  static const Duration _defaultTTL = Duration(minutes: 5);

  final Map<String, _CacheEntry> _cache = {};
  final Map<String, Timer> _timers = {};

  T? get<T>(String key) {
    final entry = _cache[key];
    if (entry == null) return null;

    if (DateTime.now().isAfter(entry.expiresAt)) {
      _cache.remove(key);
      _timers[key]?.cancel();
      _timers.remove(key);
      return null;
    }

    return entry.value as T?;
  }

  void put<T>(String key, T value, {Duration? ttl}) {
    final expiresAt = DateTime.now().add(ttl ?? _defaultTTL);

    _cache[key] = _CacheEntry(value, expiresAt);

    _timers[key]?.cancel();
    _timers[key] = Timer(ttl ?? _defaultTTL, () {
      _cache.remove(key);
      _timers.remove(key);
    });
  }

  void invalidate(String key) {
    _cache.remove(key);
    _timers[key]?.cancel();
    _timers.remove(key);
  }

  void clear() {
    _cache.clear();
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}

class _CacheEntry<T> {
  final T value;
  final DateTime expiresAt;

  _CacheEntry(this.value, this.expiresAt);
}
```

## Security Implementation

### 1. Data Encryption

```dart
// lib/core/security/encryption.dart
class EncryptionService {
  static const String _keyAlias = 'arkpos_encryption_key';

  Future<String> encrypt(String plainText) async {
    final key = await _getEncryptionKey();
    final encrypter = Encrypter(AES(key));
    final iv = IV.fromSecureRandom(16);

    final encrypted = encrypter.encrypt(plainText, iv: iv);

    return '${iv.base64}:${encrypted.base64}';
  }

  Future<String> decrypt(String encryptedText) async {
    final key = await _getEncryptionKey();
    final encrypter = Encrypter(AES(key));

    final parts = encryptedText.split(':');
    if (parts.length != 2) {
      throw ArgumentError('Invalid encrypted text format');
    }

    final iv = IV.fromBase64(parts[0]);
    final encrypted = Encrypted.fromBase64(parts[1]);

    return encrypter.decrypt(encrypted, iv: iv);
  }

  Future<Key> _getEncryptionKey() async {
    // Implement secure key storage using platform-specific APIs
    // This is a simplified example
    const storage = FlutterSecureStorage();

    String? keyString = await storage.read(key: _keyAlias);
    if (keyString == null) {
      final key = Key.fromSecureRandom(32);
      await storage.write(key: _keyAlias, value: key.base64);
      return key;
    }

    return Key.fromBase64(keyString);
  }
}
```

## Deployment

### 1. Build Configuration

```yaml
# pubspec.yaml
flutter:
  assets:
    - assets/images/
    - assets/icons/

  # Platform-specific settings
  # Android
  android:
    uses-permission:
      - android.permission.INTERNET
      - android.permission.CAMERA
      - android.permission.BLUETOOTH
      - android.permission.ACCESS_NETWORK_STATE

  # iOS
  ios:
    uses-permission:
      - ios.permission.CAMERA
      - ios.permission.BLUETOOTH

environment:
  sdk: '>=3.3.0 <4.0.0'
  flutter: '>=3.19.0'

dependencies:
  flutter:
    sdk: flutter
  riverpod: ^2.4.9
  riverpod_annotation: ^2.3.3
  drift: ^2.14.1
  sqlite3_flutter_libs: ^0.5.18
  # ... other dependencies

dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  build_runner: ^2.4.7
  riverpod_generator: ^2.3.9
  drift_dev: ^2.14.1
  # ... other dev dependencies
```

### 2. Environment Configuration

```dart
// lib/core/config/app_config.dart
class AppConfig {
  static const String environment = String.fromEnvironment(
    'FLUTTER_ENV',
    defaultValue: 'development',
  );

  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';
  static bool get isTesting => environment == 'testing';

  // API Configuration
  static String get apiBaseUrl {
    switch (environment) {
      case 'production':
        return 'https://api.arkpos.com';
      case 'staging':
        return 'https://staging-api.arkpos.com';
      default:
        return 'http://localhost:8080';
    }
  }

  // Database Configuration
  static String get databaseName {
    switch (environment) {
      case 'production':
        return 'arkpos_prod.db';
      case 'testing':
        return 'arkpos_test.db';
      default:
        return 'arkpos_dev.db';
    }
  }

  // Security Configuration
  static Duration get sessionTimeout {
    switch (environment) {
      case 'production':
        return const Duration(hours: 8);
      default:
        return const Duration(hours: 24);
    }
  }

  // Sync Configuration
  static Duration get syncInterval {
    switch (environment) {
      case 'production':
        return const Duration(minutes: 1);
      default:
        return const Duration(seconds: 30);
    }
  }
}
```

This comprehensive quickstart guide provides everything needed to implement a production-ready Flutter POS transaction module with offline synchronization, following ARKPOS Constitution principles and modern Flutter development practices.