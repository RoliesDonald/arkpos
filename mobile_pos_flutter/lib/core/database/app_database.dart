import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_sqflite/drift_sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../constants/app_constants.dart';
import '../../features/pos_transaction/data/datasources/local/tables/transactions_table.dart';
import '../../features/pos_transaction/data/datasources/local/tables/transaction_items_table.dart';
import '../../features/pos_transaction/data/datasources/local/tables/payments_table.dart';

part 'app_database.g.dart';

/// Main application database using Drift ORM
/// This is the central database for offline POS functionality
@DriftDatabase(tables: [
  Transactions,
  TransactionItems,
  Payments,
  // TODO: Add remaining tables
  // Inventory,
  // OfflineQueue,
  // SyncLogs,
  // Users,
  // Branches,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => AppConstants.dbVersion;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        // Create core POS transaction tables
        await m.createAll();

        // Create performance indexes
        await m.createIndex(Index('transactions', 'branch_id'));
        await m.createIndex(Index('transactions', 'cashier_id'));
        await m.createIndex(Index('transactions', 'status'));
        await m.createIndex(Index('transactions', 'sync_status'));
        await m.createIndex(Index('transactions', 'created_at'));
        await m.createIndex(Index('transactions', 'completed_at'));

        await m.createIndex(Index('transaction_items', 'transaction_id'));
        await m.createIndex(Index('transaction_items', 'product_id'));
        await m.createIndex(Index('transaction_items', 'product_sku'));
        await m.createIndex(Index('transaction_items', 'item_type'));

        await m.createIndex(Index('payments', 'transaction_id'));
        await m.createIndex(Index('payments', 'payment_method'));
        await m.createIndex(Index('payments', 'status'));
        await m.createIndex(Index('payments', 'authorization_code'));
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle database migrations
        print('Migrating database from version $from to $to');
        // Migration logic will be added here
      },
      beforeOpen: (OpeningDetails details) async {
        // Custom logic before database opens
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }

  /// Creates database connection
  static QueryExecutor _openConnection() {
    if (Platform.isAndroid || Platform.isIOS) {
      // Use SQLite for mobile platforms
      return LazyDatabase(() async {
        final dbFolder = await getApplicationDocumentsDirectory();
        final file = File(p.join(dbFolder.path, AppConstants.dbName));
        return DatabaseConnection(file);
      });
    } else {
      // Use in-memory database for testing/web
      return DatabaseConnection(Database.inMemory());
    }
  }

  /// Database operations for transactions
  Future<void> beginTransaction() async {
    await customStatement('BEGIN TRANSACTION');
  }

  Future<void> commitTransaction() async {
    await customStatement('COMMIT');
  }

  Future<void> rollbackTransaction() async {
    await customStatement('ROLLBACK');
  }

  /// Execute operations within a transaction
  Future<T> transaction<T>(Future<T> Function(Transaction txn) operation) async {
    return await transaction(() async {
      await beginTransaction();
      try {
        final result = await operation(this);
        await commitTransaction();
        return result;
      } catch (e) {
        await rollbackTransaction();
        rethrow;
      }
    });
  }

  /// Database health check
  Future<bool> healthCheck() async {
    try {
      await customSelect('SELECT 1').get();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get database size in bytes
  Future<int> getDatabaseSize() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, AppConstants.dbName));

      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  /// Clear all data (for development/testing)
  Future<void> clearAllData() async {
    if (AppConstants.isDebugMode) {
      // TODO: Clear all tables when defined
      print('Clearing all database data...');
    }
  }

  /// Backup database to specified path
  Future<void> backupDatabase(String backupPath) async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final sourceFile = File(p.join(dbFolder.path, AppConstants.dbName));
      final backupFile = File(backupPath);

      if (await sourceFile.exists()) {
        await sourceFile.copy(backupPath);
        print('Database backed up to: $backupPath');
      } else {
        throw Exception('Source database file not found');
      }
    } catch (e) {
      throw Exception('Failed to backup database: $e');
    }
  }

  /// Restore database from specified path
  Future<void> restoreDatabase(String backupPath) async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final targetFile = File(p.join(dbFolder.path, AppConstants.dbName));
      final backupFile = File(backupPath);

      if (await backupFile.exists()) {
        await backupFile.copy(targetFile.path);
        print('Database restored from: $backupPath');
      } else {
        throw Exception('Backup database file not found');
      }
    } catch (e) {
      throw Exception('Failed to restore database: $e');
    }
  }

  @override
  Future<void> close() async {
    super.close();
    print('Database connection closed');
  }
}

/// Database provider for dependency injection
class DatabaseProvider {
  static AppDatabase? _instance;

  static AppDatabase get instance {
    _instance ??= AppDatabase();
    return _instance!;
  }

  static Future<void> initialize() async {
    _instance = AppDatabase();
    print('Database initialized');
  }

  static Future<void> close() async {
    if (_instance != null) {
      await _instance!.close();
      _instance = null;
    }
  }
}