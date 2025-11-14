# Data Model Documentation: POS Transaction Module & Synchronization Service

**Feature**: 003-pos-transaction-sync
**Date**: 2025-11-12
**Technology Stack**: Flutter + Riverpod + Drift + SQLite (Local) + PostgreSQL (Remote)

## Overview

This data model defines the comprehensive entity relationships for the Flutter POS Transaction Module with offline synchronization capabilities. The design supports real-time inventory management, offline transaction queuing, and robust synchronization with conflict resolution.

## Core Entity Schema

### 1. Transaction Entity

```dart
// Drift Table Definition
@DataClassName('Transaction')
class Transactions extends Table {
  // Primary Keys
  TextColumn get id => text()(); // UUID v4
  IntColumn get localId => integer().autoIncrement()(); // Local SQLite primary key

  // Transaction Metadata
  TextColumn get branchId => text()(); // Multi-store isolation
  TextColumn get cashierId => text()(); // User who processed transaction
  TextColumn get shiftId => text().nullable()(); // Current shift reference
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get syncedAt => dateTime().nullable()(); // Last successful sync

  // Transaction Details
  TextColumn get status => text()(); // PENDING, COMPLETED, REFUNDED, CANCELLED
  TextColumn get syncStatus => text()(); // OFFLINE, SYNCING, SYNCED, FAILED
  RealColumn get subtotal => real()();
  RealColumn get taxAmount => real()();
  RealColumn get discountAmount => real()();
  RealColumn get totalAmount => real()();
  RealColumn get paidAmount => real()();
  RealColumn get changeAmount => real()();

  // Customer Information (Optional)
  TextColumn get customerId => text().nullable()();
  TextColumn get customerName => text().nullable()();
  TextColumn get customerPhone => text().nullable()();
  TextColumn get customerEmail => text().nullable()();

  // Business Context
  TextColumn get referenceType => text().nullable()(); // SALE, RETURN, EXCHANGE
  TextColumn get referenceId => text().nullable()(); // Reference to original transaction for returns
  TextColumn get notes => text().nullable()(); // Transaction notes

  // Sync Metadata
  IntColumn get syncAttempts => integer().withDefault(const Constant(0))();
  TextColumn get syncError => text().nullable()();
  TextColumn get localVersion => text()(); // Conflict resolution version
  TextColumn get serverVersion => text().nullable()(); // Server version after sync

  @override
  Set<Column> get primaryKey => {id};
}
```

**Entity Relationships:**
- One-to-Many with `TransactionItems` (items sold)
- One-to-Many with `Payments` (payment methods)
- Many-to-One with `Cashiers` (user data)
- Many-to-One with `Branches` (store location)
- One-to-One with `Shifts` (work period)
- One-to-Many with `SyncLogs` (sync history)

### 2. Transaction Item Entity

```dart
// Drift Table Definition
@DataClassName('TransactionItem')
class TransactionItems extends Table {
  // Primary Keys
  TextColumn get id => text()(); // UUID v4
  IntColumn get localId => integer().autoIncrement()(); // Local SQLite primary key
  TextColumn get transactionId => text()(); // Reference to Transactions.id

  // Product Information
  TextColumn get productId => text()(); // Reference to Inventory table
  TextColumn get productSku => text()(); // Product SKU for redundancy
  TextColumn get productName => text()(); // Product name snapshot at time of sale
  TextColumn get productBarcode => text().nullable()(); // Barcode for inventory tracking

  // Quantity and Pricing
  RealColumn get quantity => real()();
  RealColumn get unitPrice => real()();
  RealColumn get totalPrice => real()();
  RealColumn get discountAmount => real().withDefault(const Constant(0))();
  RealColumn get taxAmount => real().withDefault(const Constant(0))();

  // Inventory Metadata
  RealColumn get stockBefore => real()(); // Inventory level before sale
  RealColumn get stockAfter => real()(); // Inventory level after sale
  TextColumn get stockLocation => text().nullable()(); // Specific warehouse location

  // Business Context
  TextColumn get itemType => text()(); // PRODUCT, SERVICE, FEE, DISCOUNT
  TextColumn get reasonCode => text().nullable()(); // Return reason, discount reason
  TextColumn get notes => text().nullable()(); // Item-specific notes

  // Timestamps
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
```

**Entity Relationships:**
- Many-to-One with `Transactions` (parent transaction)
- Many-to-One with `Inventory` (product data)
- One-to-Many with `InventoryAdjustments` (stock changes)

### 3. Payment Entity

```dart
// Drift Table Definition
@DataClassName('Payment')
class Payments extends Table {
  // Primary Keys
  TextColumn get id => text()(); // UUID v4
  IntColumn get localId => integer().autoIncrement()(); // Local SQLite primary key
  TextColumn get transactionId => text()(); // Reference to Transactions.id

  // Payment Details
  TextColumn get paymentType => text()(); // CASH, CREDIT_CARD, DEBIT_CARD, MOBILE, GIFT_CARD
  TextColumn get paymentMethod => text()(); // Specific method: VISA, MASTERCARD, APPLE_PAY, etc.
  RealColumn get amount => real()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();

  // Payment Processing
  TextColumn get status => text()(); // PENDING, AUTHORIZED, COMPLETED, FAILED, REFUNDED
  TextColumn get authorizationCode => text().nullable()(); // Payment gateway auth code
  TextColumn get transactionReference => text().nullable()(); // External payment reference
  TextColumn get gatewayResponse => text().nullable()(); // Raw gateway response
  DateTimeColumn get processedAt => dateTime().nullable()(); // When payment was processed

  // Card Details (encrypted if stored)
  TextColumn get cardLastFour => text().nullable()();
  TextColumn get cardType => text().nullable()();
  TextColumn get cardExpiry => text().nullable()();

  // Cash Management
  RealColumn get cashTendered => real().nullable()(); // Amount received for cash payments
  RealColumn get cashChange => real().nullable()(); // Change given for cash payments
  TextColumn get cashDrawerId => text().nullable()(); // Which cash drawer was used

  // Refund Information
  TextColumn get refundReason => text().nullable()();
  TextColumn get originalPaymentId => text().nullable()(); // Reference to original payment for refunds
  DateTimeColumn get refundedAt => dateTime().nullable()();

  // Timestamps
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
```

**Entity Relationships:**
- Many-to-One with `Transactions` (parent transaction)
- Many-to-One with `CashDrawers` (cash management)
- One-to-Many with `PaymentRefunds` (refund tracking)

### 4. Offline Queue Entity

```dart
// Drift Table Definition
@DataClassName('OfflineQueueItem')
class OfflineQueue extends Table {
  // Primary Keys
  TextColumn get id => text()(); // UUID v4
  IntColumn get localId => integer().autoIncrement()(); // Local SQLite primary key

  // Queue Item Metadata
  TextColumn get entityType => text()(); // TRANSACTION, INVENTORY_ADJUSTMENT, PAYMENT
  TextColumn get entityId => text()(); // Reference to local entity ID
  TextColumn get operation => text()(); // CREATE, UPDATE, DELETE, SYNC
  TextColumn get branchId => text()(); // Multi-store isolation

  // Queue Management
  IntColumn get priority => integer().withDefault(const Constant(0))(); // 0=low, 1=normal, 2=high, 3=critical
  DateTimeColumn get queuedAt => dateTime()();
  DateTimeColumn get nextRetryAt => dateTime().nullable()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  IntColumn get maxRetries => integer().withDefault(const Constant(5))();

  // Sync Status
  TextColumn get status => text()(); // QUEUED, PROCESSING, COMPLETED, FAILED, CANCELLED
  TextColumn get errorType => text().nullable()(); // NETWORK_ERROR, VALIDATION_ERROR, CONFLICT_ERROR
  TextColumn get errorMessage => text().nullable()();

  // Payload Data (JSON serialized entity data)
  TextColumn get payload => text()(); // Complete entity data for recreation
  TextColumn get checksum => text()(); // Data integrity verification

  // Conflict Resolution
  TextColumn get conflictStrategy => text().nullable()(); // CLIENT_WINS, SERVER_WINS, MANUAL_MERGE
  TextColumn get conflictResolution => text().nullable()(); // How conflicts were resolved

  // Dependencies (for ordered processing)
  TextColumn get dependsOn => text().nullable()(); // References other queue items that must complete first

  // Metadata
  TextColumn get createdBy => text()(); // User who created this queue item
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
```

**Entity Relationships:**
- Many-to-One with various entities based on `entityType`
- Self-referencing for dependencies (`dependsOn` relationship)
- One-to-Many with `SyncLogs` (sync attempt history)

### 5. Inventory Entity

```dart
// Drift Table Definition
@DataClassName('Inventory')
class Inventory extends Table {
  // Primary Keys
  TextColumn get id => text()(); // UUID v4
  IntColumn get localId => integer().autoIncrement()(); // Local SQLite primary key
  TextColumn get productId => text()(); // Product identifier
  TextColumn get branchId => text()(); // Store location

  // Product Information
  TextColumn get sku => text()(); // Stock Keeping Unit
  TextColumn get barcode => text().nullable()(); // Product barcode
  TextColumn get name => text()(); // Product name
  TextColumn get description => text().nullable()(); // Product description
  TextColumn get category => text().nullable()(); // Product category
  TextColumn get supplier => text().nullable()(); // Supplier information

  // Stock Levels
  RealColumn get currentStock => real().withDefault(const Constant(0))();
  RealColumn get minimumStock => real().withDefault(const Constant(0))();
  RealColumn get maximumStock => real().nullable()();
  RealColumn get reorderLevel => real().nullable()();

  // Pricing Information
  RealColumn get costPrice => real()();
  RealColumn get sellPrice => real()();
  RealColumn get retailPrice => real().nullable()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();

  // Product Status
  TextColumn get status => text()(); // ACTIVE, INACTIVE, DISCONTINUED
  BoolColumn get trackInventory => boolean().withDefault(const Constant(true))();
  BoolColumn get allowNegativeStock => boolean().withDefault(const Constant(false))();
  BoolColumn get isTaxable => boolean().withDefault(const Constant(true))();

  // Location Information
  TextColumn get location => text().nullable()(); // Warehouse/bin location
  TextColumn get locationCode => text().nullable()(); // Location code for multi-location tracking
  RealColumn get reservedStock => real().withDefault(const Constant(0))(); // Stock reserved for orders

  // Sync Metadata
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  TextColumn get localVersion => text()();
  TextColumn get serverVersion => text().nullable()();

  // Timestamps
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
```

**Entity Relationships:**
- Many-to-One with `Branches` (store location)
- One-to-Many with `TransactionItems` (sales references)
- One-to-Many with `InventoryAdjustments` (stock changes)
- One-to-Many with `InventoryMovements` (movement history)

### 6. Sync Log Entity

```dart
// Drift Table Definition
@DataClassName('SyncLog')
class SyncLogs extends Table {
  // Primary Keys
  TextColumn get id => text()(); // UUID v4
  IntColumn get localId => integer().autoIncrement()(); // Local SQLite primary key

  // Sync Operation Details
  TextColumn get entityType => text()(); // TRANSACTION, INVENTORY, PAYMENT, etc.
  TextColumn get entityId => text()(); // Entity ID being synced
  TextColumn get operation => text()(); // CREATE, UPDATE, DELETE, SYNC
  TextColumn get branchId => text()(); // Store location

  // Sync Status
  TextColumn get status => text()(); // STARTED, IN_PROGRESS, COMPLETED, FAILED
  TextColumn get direction => text()(); // UPLOAD (local to server), DOWNLOAD (server to local)

  // Performance Metrics
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get durationMs => integer().nullable()(); // Sync duration in milliseconds

  // Data Metrics
  IntColumn get recordsProcessed => integer().withDefault(const Constant(0))();
  IntColumn get recordsSuccessful => integer().withDefault(const Constant(0))();
  IntColumn get recordsFailed => integer().withDefault(const Constant(0))();
  IntColumn get bytesTransferred => integer().withDefault(const Constant(0))();

  // Error Information
  TextColumn get errorType => text().nullable()(); // NETWORK_ERROR, VALIDATION_ERROR, CONFLICT_ERROR
  TextColumn get errorCode => text().nullable()(); // Specific error code from server
  TextColumn get errorMessage => text().nullable()();
  TextColumn get errorDetails => text().nullable'()(); // Detailed error information (JSON)

  // Conflict Resolution
  BoolColumn get hadConflicts => boolean().withDefault(const Constant(false))();
  TextColumn get conflictResolution => text().nullable()(); // How conflicts were resolved
  IntColumn get conflictsResolved => integer().withDefault(const Constant(0))();

  // Network Information
  TextColumn get networkType => text().nullable()(); // WIFI, MOBILE, ETHERNET
  TextColumn get serverEndpoint => text().nullable()(); // Server endpoint used
  TextColumn get apiVersion => text().nullable()(); // API version used for sync

  // Metadata
  TextColumn get sessionId => text().nullable()(); // Group related sync operations
  TextColumn get triggeredBy => text().nullable()(); // MANUAL, AUTOMATIC, SCHEDULED
  TextColumn get userId => text().nullable()(); // User who initiated manual sync
  TextColumn get deviceId => text().nullable'()(); // Device identifier

  @override
  Set<Column> get primaryKey => {id};
}
```

**Entity Relationships:**
- Many-to-One with various entities based on `entityType`
- One-to-Many relationship within same entity for batch sync sessions (`sessionId`)

## State Management with Riverpod

### 1. Transaction State Provider

```dart
// Riverpod Provider for Transaction State
@riverpod
class TransactionState extends _$TransactionState {
  @override
  TransactionModel build() {
    return TransactionModel.empty();
  }

  // Add item to current transaction
  void addItem(ProductModel product, double quantity) {
    state = state.copyWith(
      items: [
        ...state.items,
        TransactionItemModel.fromProduct(product, quantity)
      ],
      updatedAt: DateTime.now(),
    );
  }

  // Remove item from transaction
  void removeItem(String itemId) {
    state = state.copyWith(
      items: state.items.where((item) => item.id != itemId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  // Update item quantity
  void updateItemQuantity(String itemId, double quantity) {
    state = state.copyWith(
      items: state.items.map((item) {
        if (item.id == itemId) {
          return item.copyWith(
            quantity: quantity,
            totalPrice: item.unitPrice * quantity,
            updatedAt: DateTime.now(),
          );
        }
        return item;
      }).toList(),
      updatedAt: DateTime.now(),
    );
  }

  // Apply discount to transaction
  void applyDiscount(DiscountModel discount) {
    final discountAmount = _calculateDiscount(state.subtotal, discount);
    state = state.copyWith(
      discount: discount,
      discountAmount: discountAmount,
      totalAmount: state.subtotal - discountAmount + state.taxAmount,
      updatedAt: DateTime.now(),
    );
  }

  // Add payment to transaction
  void addPayment(PaymentModel payment) {
    state = state.copyWith(
      payments: [...state.payments, payment],
      paidAmount: state.paidAmount + payment.amount,
      updatedAt: DateTime.now(),
    );
  }

  // Complete transaction
  Future<void> completeTransaction() async {
    // Validate transaction
    if (!_validateTransaction()) {
      throw TransactionValidationException('Invalid transaction data');
    }

    // Create final transaction
    final transaction = state.copyWith(
      id: const Uuid().v4(),
      status: TransactionStatus.completed,
      completedAt: DateTime.now(),
    );

    // Save to local database
    await ref.read(databaseProvider).insertTransaction(transaction);

    // Add to offline queue if needed
    if (await ref.read(connectivityProvider).isOffline) {
      await ref.read(offlineQueueProvider).addToQueue(transaction);
    }

    // Reset state
    state = TransactionModel.empty();
  }
}
```

### 2. Offline Sync State Provider

```dart
@riverpod
class OfflineSyncState extends _$OfflineSyncState {
  @override
  SyncState build() {
    return const SyncState(
      isOnline: false,
      isSyncing: false,
      pendingItems: 0,
      lastSyncAt: null,
      syncProgress: 0.0,
    );
  }

  // Monitor connectivity changes
  void onConnectivityChanged(bool isOnline) {
    state = state.copyWith(isOnline: isOnline);

    if (isOnline && state.pendingItems > 0) {
      _startSyncProcess();
    }
  }

  // Start synchronization process
  Future<void> _startSyncProcess() async {
    state = state.copyWith(isSyncing: true, syncProgress: 0.0);

    try {
      final queueItems = await ref.read(offlineQueueProvider).getPendingItems();

      for (int i = 0; i < queueItems.length; i++) {
        await _syncItem(queueItems[i]);

        state = state.copyWith(
          syncProgress: (i + 1) / queueItems.length,
          pendingItems: queueItems.length - (i + 1),
        );
      }

      state = state.copyWith(
        isSyncing: false,
        lastSyncAt: DateTime.now(),
        syncProgress: 1.0,
      );
    } catch (error) {
      state = state.copyWith(
        isSyncing: false,
        syncError: error.toString(),
      );
    }
  }

  // Sync individual item
  Future<void> _syncItem(OfflineQueueItem item) async {
    try {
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
      }

      // Mark item as completed
      await ref.read(offlineQueueProvider).markCompleted(item.id);
    } catch (error) {
      // Handle sync failure
      await ref.read(offlineQueueProvider).markFailed(item.id, error);
      rethrow;
    }
  }
}
```

## Conflict Resolution Strategies

### 1. Version-Based Conflict Detection

```dart
class ConflictResolver {
  Future<ConflictResolution> resolveConflict(
    Entity localEntity,
    Entity serverEntity,
  ) async {
    // Compare versions
    final localVersion = Version.parse(localEntity.version);
    final serverVersion = Version.parse(serverEntity.version);

    if (localVersion > serverVersion) {
      return ConflictResolution.clientWins;
    } else if (serverVersion > localVersion) {
      return ConflictResolution.serverWins;
    } else {
      // Same version but different data - need manual merge
      return await _performManualMerge(localEntity, serverEntity);
    }
  }

  Future<ConflictResolution> _performManualMerge(
    Entity localEntity,
    Entity serverEntity,
  ) async {
    // Check if changes are compatible
    final conflicts = _detectConflicts(localEntity, serverEntity);

    if (conflicts.isEmpty) {
      // Auto-merge compatible changes
      return ConflictResolution.autoMerge;
    } else {
      // Require manual intervention
      return ConflictResolution.requiresManualReview;
    }
  }

  List<ConflictField> _detectConflicts(Entity local, Entity server) {
    // Implementation for detecting field-level conflicts
    return [];
  }
}
```

### 2. Entity-Specific Conflict Handlers

```dart
class TransactionConflictHandler {
  Future<TransactionModel> resolveTransactionConflict(
    TransactionModel local,
    TransactionModel server,
  ) async {
    // Priority rules for transactions
    if (local.status == TransactionStatus.completed &&
        server.status != TransactionStatus.completed) {
      // Local completion wins
      return local;
    }

    if (server.status == TransactionStatus.refunded) {
      // Refunds always take priority
      return server;
    }

    // Merge non-conflicting fields
    return local.copyWith(
      // Keep local amounts (they represent actual transaction)
      totalAmount: local.totalAmount,
      paidAmount: local.paidAmount,
      // Update server metadata
      syncedAt: DateTime.now(),
      serverVersion: server.version,
    );
  }
}

class InventoryConflictHandler {
  Future<InventoryModel> resolveInventoryConflict(
    InventoryModel local,
    InventoryModel server,
  ) async {
    // For inventory, the most recent stock level wins
    final localStockTime = local.updatedAt;
    final serverStockTime = server.updatedAt;

    if (localStockTime.isAfter(serverStockTime)) {
      return local.copyWith(
        serverVersion: server.version,
        lastSyncedAt: DateTime.now(),
      );
    } else {
      return server.copyWith(
        localVersion: local.version,
        lastSyncedAt: DateTime.now(),
      );
    }
  }
}
```

## Performance Optimization Strategies

### 1. Batch Operations

```dart
class BatchSyncService {
  static const int BATCH_SIZE = 50;

  Future<void> syncBatch(List<OfflineQueueItem> items) async {
    final batches = <List<OfflineQueueItem>>[];

    for (int i = 0; i < items.length; i += BATCH_SIZE) {
      batches.add(items.sublist(i, math.min(i + BATCH_SIZE, items.length)));
    }

    for (final batch in batches) {
      await _processBatch(batch);
    }
  }

  Future<void> _processBatch(List<OfflineQueueItem> batch) async {
    // Group by entity type for efficient processing
    final transactions = batch.where((item) => item.entityType == 'TRANSACTION').toList();
    final inventory = batch.where((item) => item.entityType == 'INVENTORY').toList();
    final payments = batch.where((item) => item.entityType == 'PAYMENT').toList();

    // Process each group in parallel
    await Future.wait([
      _syncTransactions(transactions),
      _syncInventory(inventory),
      _syncPayments(payments),
    ]);
  }
}
```

### 2. Caching Strategy

```dart
@riverpod
class InventoryCache extends _$InventoryCache {
  @override
  Map<String, InventoryModel> build() {
    return {};
  }

  Future<InventoryModel?> getInventory(String productId) async {
    // Check cache first
    if (state.containsKey(productId)) {
      return state[productId];
    }

    // Load from database
    final inventory = await ref.read(databaseProvider)
        .getInventoryByProductId(productId);

    if (inventory != null) {
      state = {...state, productId: inventory};
    }

    return inventory;
  }

  void invalidateCache(String productId) {
    final newState = Map<String, InventoryModel>.from(state);
    newState.remove(productId);
    state = newState;
  }

  void refreshCache() async {
    // Reload all inventory items
    final allInventory = await ref.read(databaseProvider).getAllInventory();

    state = {
      for (final item in allInventory) item.productId: item,
    };
  }
}
```

## Data Integrity Constraints

### 1. Database Constraints

```sql
-- Transaction Constraints
CREATE INDEX idx_transactions_branch_id ON transactions(branch_id);
CREATE INDEX idx_transactions_cashier_id ON transactions(cashier_id);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_transactions_created_at ON transactions(created_at);
CREATE UNIQUE INDEX idx_transactions_id ON transactions(id);

-- Transaction Item Constraints
CREATE INDEX idx_transaction_items_transaction_id ON transaction_items(transaction_id);
CREATE INDEX idx_transaction_items_product_id ON transaction_items(product_id);
CREATE UNIQUE INDEX idx_transaction_items_id ON transaction_items(id);

-- Payment Constraints
CREATE INDEX idx_payments_transaction_id ON payments(transaction_id);
CREATE INDEX idx_payments_status ON payments(status);
CREATE UNIQUE INDEX idx_payments_id ON payments(id);

-- Offline Queue Constraints
CREATE INDEX idx_offline_queue_status ON offline_queue(status);
CREATE INDEX idx_offline_queue_priority ON offline_queue(priority);
CREATE INDEX idx_offline_queue_next_retry ON offline_queue(next_retry_at);
CREATE UNIQUE INDEX idx_offline_queue_id ON offline_queue(id);

-- Inventory Constraints
CREATE INDEX idx_inventory_branch_id ON inventory(branch_id);
CREATE INDEX idx_inventory_product_id ON inventory(product_id);
CREATE INDEX idx_inventory_sku ON inventory(sku);
CREATE UNIQUE INDEX idx_inventory_id ON inventory(id);
```

### 2. Business Logic Constraints

```dart
class TransactionValidator {
  static void validateTransaction(TransactionModel transaction) {
    // Business rules validation
    if (transaction.totalAmount < 0) {
      throw ValidationException('Total amount cannot be negative');
    }

    if (transaction.items.isEmpty) {
      throw ValidationException('Transaction must have at least one item');
    }

    if (transaction.paidAmount < transaction.totalAmount) {
      throw ValidationException('Insufficient payment amount');
    }

    // Validate inventory availability
    for (final item in transaction.items) {
      if (item.quantity <= 0) {
        throw ValidationException('Item quantity must be positive');
      }
    }
  }

  static void validateInventoryMovement(
    InventoryModel inventory,
    double adjustment,
  ) {
    final newStock = inventory.currentStock + adjustment;

    if (!inventory.allowNegativeStock && newStock < 0) {
      throw ValidationException('Insufficient inventory stock');
    }

    if (newStock > inventory.maximumStock) {
      throw ValidationException('Stock exceeds maximum level');
    }
  }
}
```

This comprehensive data model provides the foundation for building a robust Flutter POS application with offline capabilities, real-time synchronization, and conflict resolution while maintaining data integrity across all operations.