/// Synchronization Service Contract
/// Defines the interface for offline queue management and data synchronization
/// Handles conflict resolution, retry logic, and bidirectional data sync

import 'package:arkpos/core/result.dart';

/// Abstract interface for synchronization service
abstract class SyncService {
  /// Start synchronization process
  Future<SyncResult> startSync({
    bool forceFullSync = false,
    List<String>? entityTypes,
  });

  /// Stop synchronization process
  Future<void> stopSync();

  /// Get current synchronization status
  Future<SyncStatus> getSyncStatus();

  /// Force synchronization of specific entity
  Future<SyncResult> syncEntity({
    required String entityType,
    required String entityId,
  });

  /// Sync all pending changes
  Future<BatchSyncResult> syncAllPending();

  /// Sync transactions
  Future<SyncResult> syncTransactions({
    DateTime? since,
    int limit = 100,
  });

  /// Sync inventory
  Future<SyncResult> syncInventory({
    DateTime? since,
    int limit = 100,
  });

  /// Sync configuration data
  Future<SyncResult> syncConfiguration();

  /// Handle synchronization conflicts
  Future<ConflictResolution> resolveConflict({
    required String conflictId,
    required ConflictResolutionStrategy strategy,
    dynamic resolutionData,
  });

  /// Get synchronization statistics
  Future<SyncStatistics> getSyncStatistics();

  /// Enable/disable automatic synchronization
  void setAutoSync(bool enabled);

  /// Set synchronization interval
  void setSyncInterval(Duration interval);

  /// Clear synchronization queue
  Future<void> clearSyncQueue({
    SyncQueueItemStatus? status,
    DateTime? before,
  });

  /// Retry failed sync items
  Future<BatchSyncResult> retryFailedItems({
    int? limit,
    List<String>? entityTypes,
  });

  /// Pause synchronization
  Future<void> pauseSync();

  /// Resume synchronization
  Future<void> resumeSync();

  /// Get sync logs
  Future<List<SyncLog>> getSyncLogs({
    DateTime? startDate,
    DateTime? endDate,
    SyncLogLevel? logLevel,
    int limit = 100,
  });

  /// Export sync logs
  Future<Result<SyncLogExport>> exportSyncLogs({
    required DateTime startDate,
    required DateTime endDate,
    required SyncLogExportFormat format,
  });
}

/// Repository for synchronization data
abstract class SyncRepository {
  /// Save sync queue item
  Future<void> saveSyncQueueItem(SyncQueueItem item);

  /// Update sync queue item
  Future<void> updateSyncQueueItem(SyncQueueItem item);

  /// Get sync queue item
  Future<SyncQueueItem?> getSyncQueueItem(String itemId);

  /// Get pending sync items
  Future<List<SyncQueueItem>> getPendingItems({
    int? limit,
    List<String>? entityTypes,
    int? priority,
  });

  /// Get failed sync items
  Future<List<SyncQueueItem>> getFailedItems({
    int? limit,
    List<String>? entityTypes,
  });

  /// Delete sync queue item
  Future<void> deleteSyncQueueItem(String itemId);

  /// Get items by status
  Future<List<SyncQueueItem>> getItemsByStatus(SyncQueueItemStatus status);

  /// Get items ready for retry
  Future<List<SyncQueueItem>> getItemsReadyForRetry();

  /// Update item status
  Future<void> updateItemStatus({
    required String itemId,
    required SyncQueueItemStatus status,
    String? error,
    int? retryCount,
  });

  /// Save sync log
  Future<void> saveSyncLog(SyncLog log);

  /// Get sync logs
  Future<List<SyncLog>> getSyncLogs({
    DateTime? startDate,
    DateTime? endDate,
    String? entityType,
    String? entityId,
    SyncLogLevel? logLevel,
    int limit = 100,
    int offset = 0,
  });

  /// Get sync statistics
  Future<SyncStatistics> getSyncStatistics();

  /// Clean old sync logs
  Future<void> cleanOldLogs({Duration? olderThan});

  /// Get sync conflicts
  Future<List<SyncConflict>> getSyncConflicts({
    String? entityType,
    SyncConflictStatus? status,
  });

  /// Save sync conflict
  Future<void> saveSyncConflict(SyncConflict conflict);

  /// Update sync conflict
  Future<void> updateSyncConflict(SyncConflict conflict);

  /// Delete sync conflict
  Future<void> deleteSyncConflict(String conflictId);
}

/// Conflict resolution service
abstract class ConflictResolutionService {
  /// Detect conflicts between local and server data
  Future<List<SyncConflict>> detectConflicts({
    required String entityType,
    required String entityId,
    required dynamic localData,
    required dynamic serverData,
  });

  /// Auto-resolve conflict using strategy
  Future<ConflictResolution> autoResolveConflict({
    required SyncConflict conflict,
    required ConflictResolutionStrategy strategy,
  });

  /// Manual conflict resolution
  Future<ConflictResolution> manualResolveConflict({
    required String conflictId,
    required dynamic resolvedData,
    required String resolutionReason,
    String? resolvedBy,
  });

  /// Get conflict resolution suggestions
  Future<List<ConflictResolutionSuggestion>> getResolutionSuggestions({
    required SyncConflict conflict,
  });

  /// Apply conflict resolution
  Future<void> applyConflictResolution({
    required String conflictId,
    required ConflictResolution resolution,
  });

  /// Validate conflict resolution
  Future<Result<void>> validateResolution({
    required SyncConflict conflict,
    required ConflictResolution resolution,
  });

  /// Get conflict history for entity
  Future<List<SyncConflict>> getConflictHistory({
    required String entityType,
    required String entityId,
  });
}

/// Connectivity monitoring service
abstract class ConnectivityService {
  /// Stream of connectivity changes
  Stream<ConnectivityEvent> get connectivityEvents;

  /// Check current connectivity status
  Future<ConnectivityStatus> getCurrentStatus();

  /// Test server connectivity
  Future<bool> testServerConnection({
    Duration timeout = const Duration(seconds: 10),
  });

  /// Monitor connectivity
  void startMonitoring();

  /// Stop monitoring
  void stopMonitoring();

  /// Get connection quality
  Future<ConnectionQuality> getConnectionQuality();

  /// Get network information
  Future<NetworkInfo> getNetworkInfo();
}

/// Sync queue management service
abstract class SyncQueueService {
  /// Add item to sync queue
  Future<String> addToQueue({
    required String entityType,
    required String entityId,
    required SyncOperation operation,
    required Map<String, dynamic> data,
    int priority = 0,
    String? dependsOn,
    Map<String, dynamic>? metadata,
  });

  /// Add batch items to sync queue
  Future<List<String>> addBatchToQueue({
    required List<SyncQueueItemRequest> items,
  });

  /// Remove item from queue
  Future<void> removeFromQueue(String itemId);

  /// Update item priority
  Future<void> updatePriority({
    required String itemId,
    required int priority,
  });

  /// Get queue statistics
  Future<QueueStatistics> getQueueStatistics();

  /// Get items by priority
  Future<List<SyncQueueItem>> getItemsByPriority({
    int minPriority = 0,
    int maxPriority = 10,
    int limit = 50,
  });

  /// Get dependent items
  Future<List<SyncQueueItem>> getDependentItems(String itemId);

  /// Check for circular dependencies
  Future<bool> hasCircularDependency(String itemId);

  /// Optimize queue order
  Future<void> optimizeQueueOrder();

  /// Pause queue processing
  void pauseQueue();

  /// Resume queue processing
  void resumeQueue();

  /// Is queue processing active
  bool get isProcessingActive;
}

/// Background sync service
abstract class BackgroundSyncService {
  /// Start background sync
  Future<void> startBackgroundSync();

  /// Stop background sync
  Future<void> stopBackgroundSync();

  /// Schedule periodic sync
  Future<void> schedulePeriodicSync({
    required Duration interval,
    bool requireWifi = false,
    bool requireCharging = false,
  });

  /// Cancel scheduled sync
  Future<void> cancelScheduledSync();

  /// Get next scheduled sync time
  Future<DateTime?> getNextScheduledSync();

  /// Force background sync
  Future<SyncResult> forceBackgroundSync();

  /// Configure background sync settings
  void configureSettings({
    bool? enableAutoSync,
    Duration? syncInterval,
    bool? requireWifi,
    bool? requireCharging,
    int? maxRetries,
    Duration? retryDelay,
  });

  /// Get background sync status
  Future<BackgroundSyncStatus> getBackgroundSyncStatus();
}

/// Sync event service
abstract class SyncEventService {
  /// Stream of sync events
  Stream<SyncEvent> get syncEvents;

  /// Stream of conflict events
  Stream<ConflictEvent> get conflictEvents;

  /// Stream of queue events
  Stream<QueueEvent> get queueEvents;

  /// Stream of connectivity events
  Stream<ConnectivityEvent> get connectivityEvents;

  /// Publish sync event
  void publishSyncEvent(SyncEvent event);

  /// Subscribe to entity-specific events
  Stream<SyncEvent> subscribeToEntityEvents(String entityType);

  /// Subscribe to sync status changes
  Stream<SyncStatusChangeEvent> subscribeToStatusChanges();
}

/// Sync performance monitoring
abstract class SyncPerformanceService {
  /// Start performance monitoring
  void startMonitoring();

  /// Stop performance monitoring
  void stopMonitoring();

  /// Record sync metrics
  void recordMetrics(SyncMetrics metrics);

  /// Get performance report
  Future<PerformanceReport> getPerformanceReport({
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Get sync performance trends
  Future<List<PerformanceTrend>> getPerformanceTrends({
    required DateTime startDate,
    required DateTime endDate,
    Duration? interval,
  });

  /// Identify performance bottlenecks
  Future<List<PerformanceBottleneck>> identifyBottlenecks();

  /// Get optimization recommendations
  Future<List<OptimizationRecommendation>> getOptimizationRecommendations();
}

/// Enums for synchronization
enum SyncOperation {
  create,
  update,
  delete,
  sync,
  merge,
  conflict,
}

enum SyncQueueItemStatus {
  queued,
  processing,
  completed,
  failed,
  cancelled,
  retrying,
}

enum SyncLogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

enum ConflictResolutionStrategy {
  clientWins,
  serverWins,
  manual,
  autoMerge,
  keepBoth,
  discardOne,
}

enum SyncConflictStatus {
  pending,
  resolved,
  ignored,
  escalated,
}

enum ConnectivityStatus {
  online,
  offline,
  connecting,
  disconnecting,
  unknown,
}

enum ConnectionQuality {
  excellent,
  good,
  fair,
  poor,
  unknown,
}

enum SyncEventType {
  started,
  completed,
  failed,
  paused,
  resumed,
  conflict,
  error,
  warning,
  info,
}

enum ConflictEventType {
  detected,
  resolved,
  escalated,
  ignored,
}

enum QueueEventType {
  itemAdded,
  itemProcessed,
  itemFailed,
  itemRetried,
  priorityChanged,
  queuePaused,
  queueResumed,
}

enum ConnectivityEventType {
  connected,
  disconnected,
  qualityChanged,
  typeChanged,
}

/// Value objects and models
class SyncResult {
  final bool success;
  final String? error;
  final SyncErrorType? errorType;
  final int itemsProcessed;
  final int itemsSuccessful;
  final int itemsFailed;
  final Duration duration;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  const SyncResult({
    required this.success,
    this.error,
    this.errorType,
    required this.itemsProcessed,
    required this.itemsSuccessful,
    required this.itemsFailed,
    required this.duration,
    required this.timestamp,
    this.metadata,
  });
}

class BatchSyncResult {
  final List<SyncResult> results;
  final int totalItems;
  final int successfulItems;
  final int failedItems;
  final Duration totalDuration;
  final DateTime startedAt;
  final DateTime completedAt;

  const BatchSyncResult({
    required this.results,
    required this.totalItems,
    required this.successfulItems,
    required this.failedItems,
    required this.totalDuration,
    required this.startedAt,
    required this.completedAt,
  });

  bool get isSuccess => failedItems == 0;
}

class SyncStatus {
  final bool isOnline;
  final bool isSyncing;
  final bool autoSyncEnabled;
  final int pendingItems;
  final int failedItems;
  final int processingItems;
  final DateTime? lastSyncAt;
  final DateTime? nextSyncAt;
  final String? lastError;
  final double syncProgress;
  final SyncQueueItemStatus? currentStatus;

  const SyncStatus({
    required this.isOnline,
    required this.isSyncing,
    required this.autoSyncEnabled,
    required this.pendingItems,
    required this.failedItems,
    required this.processingItems,
    this.lastSyncAt,
    this.nextSyncAt,
    this.lastError,
    required this.syncProgress,
    this.currentStatus,
  });
}

class SyncQueueItem {
  final String id;
  final String entityType;
  final String entityId;
  final SyncOperation operation;
  final Map<String, dynamic> data;
  final int priority;
  final SyncQueueItemStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? nextRetryAt;
  final int retryCount;
  final int maxRetries;
  final String? error;
  final String? dependsOn;
  final Map<String, dynamic>? metadata;
  final String? checksum;

  const SyncQueueItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.data,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.nextRetryAt,
    required this.retryCount,
    required this.maxRetries,
    this.error,
    this.dependsOn,
    this.metadata,
    this.checksum,
  });
}

class SyncConflict {
  final String id;
  final String entityType;
  final String entityId;
  final SyncConflictStatus status;
  final dynamic localData;
  final dynamic serverData;
  final String conflictType;
  final String conflictDescription;
  final DateTime detectedAt;
  final DateTime? resolvedAt;
  final String? resolvedBy;
  final ConflictResolutionStrategy? resolutionStrategy;
  final dynamic resolvedData;
  final Map<String, dynamic>? metadata;

  const SyncConflict({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.status,
    this.localData,
    this.serverData,
    required this.conflictType,
    required this.conflictDescription,
    required this.detectedAt,
    this.resolvedAt,
    this.resolvedBy,
    this.resolutionStrategy,
    this.resolvedData,
    this.metadata,
  });
}

class ConflictResolution {
  final String conflictId;
  final ConflictResolutionStrategy strategy;
  final dynamic resolvedData;
  final String resolutionReason;
  final String? resolvedBy;
  final DateTime resolvedAt;

  const ConflictResolution({
    required this.conflictId,
    required this.strategy,
    this.resolvedData,
    required this.resolutionReason,
    this.resolvedBy,
    required this.resolvedAt,
  });
}

class SyncLog {
  final String id;
  final String entityType;
  final String? entityId;
  final SyncOperation operation;
  final SyncLogLevel level;
  final String message;
  final DateTime timestamp;
  final Duration? duration;
  final int? itemsProcessed;
  final String? error;
  final Map<String, dynamic>? metadata;
  final String? sessionId;

  const SyncLog({
    required this.id,
    required this.entityType,
    this.entityId,
    required this.operation,
    required this.level,
    required this.message,
    required this.timestamp,
    this.duration,
    this.itemsProcessed,
    this.error,
    this.metadata,
    this.sessionId,
  });
}

class SyncStatistics {
  final int totalItems;
  final int pendingItems;
  final int completedItems;
  final int failedItems;
  final int retriedItems;
  final double averageRetries;
  final Duration averageSyncTime;
  final DateTime? lastSuccessfulSync;
  final DateTime? lastFailedSync;
  final Map<String, int> itemsByEntityType;
  final Map<String, int> itemsByStatus;
  final Map<SyncErrorType, int> errorsByType;

  const SyncStatistics({
    required this.totalItems,
    required this.pendingItems,
    required this.completedItems,
    required this.failedItems,
    required this.retriedItems,
    required this.averageRetries,
    required this.averageSyncTime,
    this.lastSuccessfulSync,
    this.lastFailedSync,
    required this.itemsByEntityType,
    required this.itemsByStatus,
    required this.errorsByType,
  });
}

class QueueStatistics {
  final int totalItems;
  final int queuedItems;
  final int processingItems;
  final int completedItems;
  final int failedItems;
  final int itemsByPriority;
  final Duration averageWaitTime;
  final Duration averageProcessingTime;
  final int throughputPerMinute;
  final List<QueueItemStatus> statusDistribution;
  final List<int> priorityDistribution;

  const QueueStatistics({
    required this.totalItems,
    required this.queuedItems,
    required this.processingItems,
    required this.completedItems,
    required this.failedItems,
    required this.itemsByPriority,
    required this.averageWaitTime,
    required this.averageProcessingTime,
    required this.throughputPerMinute,
    required this.statusDistribution,
    required this.priorityDistribution,
  });
}

/// Event classes
class SyncEvent {
  final SyncEventType type;
  final String? entityType;
  final String? entityId;
  final String? message;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  const SyncEvent({
    required this.type,
    this.entityType,
    this.entityId,
    this.message,
    required this.timestamp,
    this.data,
  });
}

class ConflictEvent {
  final ConflictEventType type;
  final String conflictId;
  final String entityType;
  final String entityId;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  const ConflictEvent({
    required this.type,
    required this.conflictId,
    required this.entityType,
    required this.entityId,
    required this.timestamp,
    this.data,
  });
}

class QueueEvent {
  final QueueEventType type;
  final String? itemId;
  final String? entityType;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  const QueueEvent({
    required this.type,
    this.itemId,
    this.entityType,
    required this.timestamp,
    this.data,
  });
}

class ConnectivityEvent {
  final ConnectivityEventType type;
  final ConnectivityStatus status;
  final ConnectionQuality? quality;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  const ConnectivityEvent({
    required this.type,
    required this.status,
    this.quality,
    required this.timestamp,
    this.data,
  });
}

/// Request models
class SyncQueueItemRequest {
  final String entityType;
  final String entityId;
  final SyncOperation operation;
  final Map<String, dynamic> data;
  final int priority;
  final String? dependsOn;
  final Map<String, dynamic>? metadata;

  const SyncQueueItemRequest({
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.data,
    this.priority = 0,
    this.dependsOn,
    this.metadata,
  });
}

/// Error types
enum SyncErrorType {
  networkError,
  serverError,
  validationError,
  authenticationError,
  conflictError,
  timeoutError,
  dataCorruption,
  quotaExceeded,
  rateLimited,
  unknownError,
}

class SyncError {
  final SyncErrorType type;
  final String message;
  final String? code;
  final int? statusCode;
  final Map<String, dynamic>? details;
  final DateTime timestamp;

  const SyncError({
    required this.type,
    required this.message,
    this.code,
    this.statusCode,
    this.details,
    required this.timestamp,
  });
}