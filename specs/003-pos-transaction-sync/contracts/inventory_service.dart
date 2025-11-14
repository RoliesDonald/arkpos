/// Inventory Service Contract
/// Defines the interface for inventory management and real-time stock tracking
/// Supports offline operations with synchronization to central inventory system

import 'package:arkpos/models/inventory.dart';
import 'package:arkpos/core/result.dart';

/// Abstract interface for inventory management service
abstract class InventoryService {
  /// Get product by SKU or barcode
  Future<Result<Product>> getProduct(String identifier);

  /// Get product by ID
  Future<Result<Product>> getProductById(String productId);

  /// Search products by name or description
  Future<Result<List<Product>>> searchProducts({
    required String query,
    String? categoryId,
    bool includeInactive = false,
    int limit = 50,
    int offset = 0,
  });

  /// Get products by category
  Future<Result<List<Product>>> getProductsByCategory(
    String categoryId, {
    int limit = 100,
    int offset = 0,
  });

  /// Check stock availability
  Future<Result<StockStatus>> checkStock({
    required String productId,
    required String branchId,
    double quantity = 1.0,
  });

  /// Reserve stock for transaction
  Future<Result<StockReservation>> reserveStock({
    required String productId,
    required String branchId,
    required double quantity,
    required String transactionId,
    Duration? ttl,
  });

  /// Release reserved stock
  Future<Result<void>> releaseStockReservation({
    required String reservationId,
    double? releaseQuantity,
  });

  /// Get current stock levels
  Future<Result<Map<String, StockLevel>>> getCurrentStockLevels({
    required String branchId,
    List<String>? productIds,
  });

  /// Update stock level
  Future<Result<StockAdjustment>> adjustStock({
    required String productId,
    required String branchId,
    required double quantity,
    required StockAdjustmentType adjustmentType,
    required String reason,
    String? referenceId,
    Map<String, dynamic>? metadata,
  });

  /// Batch stock update
  Future<Result<List<StockAdjustment>>> batchAdjustStock({
    required List<StockAdjustmentRequest> adjustments,
  });

  /// Get low stock alerts
  Future<Result<List<LowStockAlert>>> getLowStockAlerts({
    required String branchId,
    StockAlertLevel? alertLevel,
  });

  /// Get stock movements
  Future<Result<List<StockMovement>>> getStockMovements({
    required String productId,
    required String branchId,
    DateTime? startDate,
    DateTime? endDate,
    StockMovementType? movementType,
    int limit = 100,
  });

  /// Transfer stock between branches
  Future<Result<StockTransfer>> createStockTransfer({
    required String productId,
    required String fromBranchId,
    required String toBranchId,
    required double quantity,
    required String reason,
    DateTime? expectedDeliveryDate,
  });

  /// Get pending stock transfers
  Future<Result<List<StockTransfer>>> getPendingTransfers({
    required String branchId,
    TransferStatus? status,
  });

  /// Complete stock transfer
  Future<Result<void>> completeStockTransfer({
    required String transferId,
    required double receivedQuantity,
    String? notes,
  });

  /// Sync inventory with server
  Future<SyncResult> syncInventory({bool forceFullSync = false});

  /// Get inventory conflicts
  Future<Result<List<InventoryConflict>>> getInventoryConflicts();

  /// Resolve inventory conflict
  Future<Result<void>> resolveInventoryConflict({
    required String conflictId,
    required InventoryResolution resolution,
  });
}

/// Repository for inventory data persistence
abstract class InventoryRepository {
  /// Save product to local database
  Future<void> saveProduct(Product product);

  /// Update product in local database
  Future<void> updateProduct(Product product);

  /// Get product from local database
  Future<Product?> getProductLocal(String productId);

  /// Get products from local database
  Future<List<Product>> getProductsLocal({
    String? categoryId,
    bool includeInactive = false,
    int limit = 100,
    int offset = 0,
  });

  /// Delete product from local database
  Future<void> deleteProduct(String productId);

  /// Save stock level
  Future<void> saveStockLevel(StockLevel stockLevel);

  /// Update stock level
  Future<void> updateStockLevel(StockLevel stockLevel);

  /// Get stock level
  Future<StockLevel?> getStockLevelLocal({
    required String productId,
    required String branchId,
  });

  /// Get all stock levels for branch
  Future<List<StockLevel>> getStockLevelsLocal(String branchId);

  /// Save stock movement
  Future<void> saveStockMovement(StockMovement movement);

  /// Get stock movements
  Future<List<StockMovement>> getStockMovementsLocal({
    String? productId,
    String? branchId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 100,
  });

  /// Get pending sync items
  Future<List<InventorySyncItem>> getPendingSyncItems();

  /// Mark item as synced
  Future<void> markItemSynced(String syncItemId);
}

/// Real-time inventory updates service
abstract class InventoryEventService {
  /// Stream of stock level updates
  Stream<StockUpdateEvent> get stockUpdates;

  /// Stream of product updates
  Stream<ProductUpdateEvent> get productUpdates;

  /// Stream of low stock alerts
  Stream<LowStockAlertEvent> get lowStockAlerts;

  /// Stream of transfer updates
  Stream<TransferUpdateEvent> get transferUpdates;

  /// Subscribe to branch inventory events
  Stream<InventoryEvent> subscribeToBranchEvents(String branchId);

  /// Subscribe to product events
  Stream<InventoryEvent> subscribeToProductEvents(String productId);
}

/// Inventory caching service
abstract class InventoryCacheService {
  /// Cache product data
  Future<void> cacheProduct(Product product);

  /// Get cached product
  Future<Product?> getCachedProduct(String productId);

  /// Cache stock levels
  Future<void> cacheStockLevels({
    required String branchId,
    required List<StockLevel> stockLevels,
  });

  /// Get cached stock level
  Future<StockLevel?> getCachedStockLevel({
    required String productId,
    required String branchId,
  });

  /// Invalidate product cache
  Future<void> invalidateProductCache(String productId);

  /// Invalidate branch cache
  Future<void> invalidateBranchCache(String branchId);

  /// Clear all cache
  Future<void> clearCache();

  /// Get cache statistics
  Future<CacheStatistics> getCacheStatistics();
}

/// Inventory analytics service
abstract class InventoryAnalyticsService {
  /// Get inventory valuation
  Future<Result<InventoryValuation>> getInventoryValuation({
    required String branchId,
    DateTime? asOfDate,
  });

  /// Get sales velocity
  Future<Result<List<ProductSalesVelocity>>> getSalesVelocity({
    required String branchId,
    required DateTime startDate,
    required DateTime endDate,
    int? limit,
  });

  /// Get inventory turnover
  Future<Result<InventoryTurnover>> getInventoryTurnover({
    required String branchId,
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Get stockout analysis
  Future<Result<StockoutAnalysis>> getStockoutAnalysis({
    required String branchId,
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Get dead stock report
  Future<Result<List<DeadStockItem>>> getDeadStockReport({
    required String branchId,
    int daysThreshold = 90,
  });

  /// Generate inventory report
  Future<Result<InventoryReport>> generateInventoryReport({
    required ReportType reportType,
    required String branchId,
    Map<String, dynamic>? parameters,
  });
}

/// Configuration service for inventory settings
abstract class InventoryConfigService {
  /// Get inventory configuration
  Future<InventoryConfig> getConfig({String? branchId});

  /// Update inventory configuration
  Future<Result<void>> updateConfig({
    required InventoryConfig config,
    String? branchId,
  });

  /// Get stock alert configuration
  Future<StockAlertConfig> getStockAlertConfig({String? branchId});

  /// Update stock alert configuration
  Future<Result<void>> updateStockAlertConfig({
    required StockAlertConfig config,
    String? branchId,
  });

  /// Get transfer configuration
  Future<TransferConfig> getTransferConfig({String? branchId});

  /// Update transfer configuration
  Future<Result<void>> updateTransferConfig({
    required TransferConfig config,
    String? branchId,
  });
}

/// Enums for inventory operations
enum StockAdjustmentType {
  sale,
  return_,
  transferIn,
  transferOut,
  adjustment,
  damage,
  loss,
  received,
  cycleCount,
  physicalInventory,
}

enum StockMovementType {
  in,
  out,
  transfer,
  adjustment,
  sale,
  return_,
  damage,
  loss,
}

enum StockAlertLevel {
  warning,
  critical,
  outOfStock,
}

enum TransferStatus {
  pending,
  inTransit,
  received,
  cancelled,
  partial,
}

enum InventoryConflictType {
  quantityMismatch,
  priceMismatch,
  productMismatch,
  timingConflict,
  dataCorruption,
}

enum InventoryResolution {
  acceptLocal,
  acceptServer,
  merge,
  manualReview,
}

enum ReportType {
  currentInventory,
  inventoryMovement,
  lowStock,
  deadStock,
  valuation,
  turnover,
  salesVelocity,
  stockoutAnalysis,
}

enum CacheStatus {
  fresh,
  stale,
  expired,
  invalid,
}

/// Value objects and models
class StockStatus {
  final String productId;
  final String branchId;
  final double currentStock;
  final double requestedQuantity;
  final bool isAvailable;
  final bool isLowStock;
  final bool isOutOfStock;
  final DateTime lastUpdated;

  const StockStatus({
    required this.productId,
    required this.branchId,
    required this.currentStock,
    required this.requestedQuantity,
    required this.isAvailable,
    required this.isLowStock,
    required this.isOutOfStock,
    required this.lastUpdated,
  });
}

class StockReservation {
  final String id;
  final String productId;
  final String branchId;
  final double quantity;
  final String transactionId;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isExpired;
  final bool isReleased;

  const StockReservation({
    required this.id,
    required this.productId,
    required this.branchId,
    required this.quantity,
    required this.transactionId,
    required this.createdAt,
    this.expiresAt,
    required this.isExpired,
    required this.isReleased,
  });
}

class StockLevel {
  final String productId;
  final String branchId;
  final double currentStock;
  final double minimumStock;
  final double maximumStock;
  final double reorderLevel;
  final double reservedStock;
  final double availableStock;
  final DateTime lastUpdated;
  final String? lastUpdatedBy;
  final String location;
  final String locationCode;

  const StockLevel({
    required this.productId,
    required this.branchId,
    required this.currentStock,
    required this.minimumStock,
    required this.maximumStock,
    required this.reorderLevel,
    required this.reservedStock,
    required this.availableStock,
    required this.lastUpdated,
    this.lastUpdatedBy,
    required this.location,
    required this.locationCode,
  });
}

class StockAdjustment {
  final String id;
  final String productId;
  final String branchId;
  final double quantity;
  final StockAdjustmentType adjustmentType;
  final String reason;
  final String? referenceId;
  final double stockBefore;
  final double stockAfter;
  final String createdBy;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  const StockAdjustment({
    required this.id,
    required this.productId,
    required this.branchId,
    required this.quantity,
    required this.adjustmentType,
    required this.reason,
    this.referenceId,
    required this.stockBefore,
    required this.stockAfter,
    required this.createdBy,
    required this.createdAt,
    this.metadata,
  });
}

class StockMovement {
  final String id;
  final String productId;
  final String branchId;
  final StockMovementType movementType;
  final double quantity;
  final double unitCost;
  final double totalCost;
  final String referenceId;
  final String referenceType;
  final String reason;
  final String createdBy;
  final DateTime createdAt;

  const StockMovement({
    required this.id,
    required this.productId,
    required this.branchId,
    required this.movementType,
    required this.quantity,
    required this.unitCost,
    required this.totalCost,
    required this.referenceId,
    required this.referenceType,
    required this.reason,
    required this.createdBy,
    required this.createdAt,
  });
}

class StockTransfer {
  final String id;
  final String productId;
  final String fromBranchId;
  final String toBranchId;
  final double quantity;
  final double quantityReceived;
  final TransferStatus status;
  final String reason;
  final DateTime? requestedAt;
  final DateTime? shippedAt;
  final DateTime? receivedAt;
  final DateTime? expectedDeliveryDate;
  final String requestedBy;
  final String? approvedBy;
  final String? shippedBy;
  final String? receivedBy;
  final List<String> trackingNumbers;
  final Map<String, dynamic>? notes;

  const StockTransfer({
    required this.id,
    required this.productId,
    required this.fromBranchId,
    required this.toBranchId,
    required this.quantity,
    required this.quantityReceived,
    required this.status,
    required this.reason,
    this.requestedAt,
    this.shippedAt,
    this.receivedAt,
    this.expectedDeliveryDate,
    required this.requestedBy,
    this.approvedBy,
    this.shippedBy,
    this.receivedBy,
    required this.trackingNumbers,
    this.notes,
  });
}

class LowStockAlert {
  final String id;
  final String productId;
  final String branchId;
  final double currentStock;
  final double minimumStock;
  final StockAlertLevel alertLevel;
  final DateTime createdAt;
  final bool isAcknowledged;
  final DateTime? acknowledgedAt;
  final String? acknowledgedBy;

  const LowStockAlert({
    required this.id,
    required this.productId,
    required this.branchId,
    required this.currentStock,
    required this.minimumStock,
    required this.alertLevel,
    required this.createdAt,
    required this.isAcknowledged,
    this.acknowledgedAt,
    this.acknowledgedBy,
  });
}

class InventoryConflict {
  final String id;
  final String productId;
  final String branchId;
  final InventoryConflictType conflictType;
  final dynamic localValue;
  final dynamic serverValue;
  final DateTime conflictDetected;
  final String? resolution;
  final DateTime? resolvedAt;
  final String? resolvedBy;

  const InventoryConflict({
    required this.id,
    required this.productId,
    required this.branchId,
    required this.conflictType,
    this.localValue,
    this.serverValue,
    required this.conflictDetected,
    this.resolution,
    this.resolvedAt,
    this.resolvedBy,
  });
}

/// Event types for real-time updates
enum InventoryEventType {
  stockUpdated,
  productUpdated,
  lowStockAlert,
  transferCreated,
  transferUpdated,
  conflictDetected,
  cacheUpdated,
}

class StockUpdateEvent {
  final String productId;
  final String branchId;
  final double previousStock;
  final double newStock;
  final String reason;
  final DateTime timestamp;

  const StockUpdateEvent({
    required this.productId,
    required this.branchId,
    required this.previousStock,
    required this.newStock,
    required this.reason,
    required this.timestamp,
  });
}

class ProductUpdateEvent {
  final String productId;
  final ProductUpdateType updateType;
  final Map<String, dynamic> changedFields;
  final DateTime timestamp;

  const ProductUpdateEvent({
    required this.productId,
    required this.updateType,
    required this.changedFields,
    required this.timestamp,
  });
}

enum ProductUpdateType {
  created,
  updated,
  deleted,
  priceChanged,
  statusChanged,
}

/// Configuration models
class InventoryConfig {
  final bool allowNegativeStock;
  final bool trackSerialNumbers;
  final bool trackExpiryDates;
  final bool autoReorder;
  final int syncIntervalMinutes;
  final int cacheTTLMinutes;
  final int lowStockAlertThreshold;
  final int batchSize;

  const InventoryConfig({
    required this.allowNegativeStock,
    required this.trackSerialNumbers,
    required this.trackExpiryDates,
    required this.autoReorder,
    required this.syncIntervalMinutes,
    required this.cacheTTLMinutes,
    required this.lowStockAlertThreshold,
    required this.batchSize,
  });
}

class StockAlertConfig {
  final double warningThreshold;
  final double criticalThreshold;
  final bool enableEmailAlerts;
  final bool enablePushAlerts;
  final List<String> alertRecipients;
  final String emailTemplate;

  const StockAlertConfig({
    required this.warningThreshold,
    required this.criticalThreshold,
    required this.enableEmailAlerts,
    required this.enablePushAlerts,
    required this.alertRecipients,
    required this.emailTemplate,
  });
}

/// Request models
class StockAdjustmentRequest {
  final String productId;
  final String branchId;
  final double quantity;
  final StockAdjustmentType adjustmentType;
  final String reason;
  final String? referenceId;
  final Map<String, dynamic>? metadata;

  const StockAdjustmentRequest({
    required this.productId,
    required this.branchId,
    required this.quantity,
    required this.adjustmentType,
    required this.reason,
    this.referenceId,
    this.metadata,
  });
}