import 'package:equatable/equatable.dart';
import 'package:arkpos_flutter/features/pos_transaction/domain/entities/transaction_item.dart';
import 'package:arkpos_flutter/features/pos_transaction/domain/entities/payment.dart';

class Transaction extends Equatable {
  final String id;
  final int localId;
  final String branchId;
  final String cashierId;
  final String? shiftId;
  final String? customerId;
  final String? customerName;
  final String? customerPhone;
  final String? customerEmail;
  final TransactionType type;
  final TransactionStatus status;
  final String syncStatus;
  final double subtotal;
  final double taxAmount;
  final double discountAmount;
  final double totalAmount;
  final double paidAmount;
  final double changeAmount;
  final String? referenceType;
  final String? referenceId;
  final String? notes;
  final int syncAttempts;
  final String? syncError;
  final String localVersion;
  final String? serverVersion;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? syncedAt;
  final List<TransactionItem> items;
  final List<Payment> payments;
  final Map<String, dynamic>? metadata;

  const Transaction({
    required this.id,
    required this.localId,
    required this.branchId,
    required this.cashierId,
    this.shiftId,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.customerEmail,
    required this.type,
    required this.status,
    required this.syncStatus,
    required this.subtotal,
    required this.taxAmount,
    required this.discountAmount,
    required this.totalAmount,
    required this.paidAmount,
    required this.changeAmount,
    this.referenceType,
    this.referenceId,
    this.notes,
    required this.syncAttempts,
    this.syncError,
    required this.localVersion,
    this.serverVersion,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.syncedAt,
    this.items = const [],
    this.payments = const [],
    this.metadata,
  });

  Transaction copyWith({
    String? id,
    int? localId,
    String? branchId,
    String? cashierId,
    String? shiftId,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    TransactionType? type,
    TransactionStatus? status,
    String? syncStatus,
    double? subtotal,
    double? taxAmount,
    double? discountAmount,
    double? totalAmount,
    double? paidAmount,
    double? changeAmount,
    String? referenceType,
    String? referenceId,
    String? notes,
    int? syncAttempts,
    String? syncError,
    String? localVersion,
    String? serverVersion,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    DateTime? syncedAt,
    List<TransactionItem>? items,
    List<Payment>? payments,
    Map<String, dynamic>? metadata,
  }) {
    return Transaction(
      id: id ?? this.id,
      localId: localId ?? this.localId,
      branchId: branchId ?? this.branchId,
      cashierId: cashierId ?? this.cashierId,
      shiftId: shiftId ?? this.shiftId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      type: type ?? this.type,
      status: status ?? this.status,
      syncStatus: syncStatus ?? this.syncStatus,
      subtotal: subtotal ?? this.subtotal,
      taxAmount: taxAmount ?? this.taxAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      changeAmount: changeAmount ?? this.changeAmount,
      referenceType: referenceType ?? this.referenceType,
      referenceId: referenceId ?? this.referenceId,
      notes: notes ?? this.notes,
      syncAttempts: syncAttempts ?? this.syncAttempts,
      syncError: syncError ?? this.syncError,
      localVersion: localVersion ?? this.localVersion,
      serverVersion: serverVersion ?? this.serverVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      items: items ?? this.items,
      payments: payments ?? this.payments,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        localId,
        branchId,
        cashierId,
        shiftId,
        customerId,
        customerName,
        customerPhone,
        customerEmail,
        type,
        status,
        syncStatus,
        subtotal,
        taxAmount,
        discountAmount,
        totalAmount,
        paidAmount,
        changeAmount,
        referenceType,
        referenceId,
        notes,
        syncAttempts,
        syncError,
        localVersion,
        serverVersion,
        createdAt,
        updatedAt,
        completedAt,
        syncedAt,
        items,
        payments,
        metadata,
      ];

  @override
  String toString() {
    return 'Transaction{id: $id, branchId: $branchId, status: $status, totalAmount: $totalAmount}';
  }

  bool get isPending => status == TransactionStatus.pending;
  bool get isInProgress => status == TransactionStatus.inProgress;
  bool get isCompleted => status == TransactionStatus.completed;
  bool get isCancelled => status == TransactionStatus.cancelled;
  bool get isRefunded => status == TransactionStatus.refunded;
  bool get isVoided => status == TransactionStatus.voided;

  bool get isOffline => syncStatus == 'OFFLINE';
  bool get isSynced => syncStatus == 'SYNCED';
  bool get isSyncing => syncStatus == 'SYNCING';
  bool get hasSyncError => syncStatus == 'ERROR';

  bool get hasSufficientPayment => paidAmount >= totalAmount;
  bool get needsChange => paidAmount > totalAmount;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity.toInt());
  double get averageItemPrice => items.isEmpty ? 0.0 : totalAmount / items.length;
}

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

class TransactionSummary extends Equatable {
  final int totalTransactions;
  final double totalSales;
  final double averageSale;
  final Map<PaymentMethod, double> paymentBreakdown;
  final int itemCount;
  final double totalTax;
  final double totalDiscount;

  const TransactionSummary({
    required this.totalTransactions,
    required this.totalSales,
    required this.averageSale,
    required this.paymentBreakdown,
    required this.itemCount,
    required this.totalTax,
    required this.totalDiscount,
  });

  @override
  List<Object?> get props => [
        totalTransactions,
        totalSales,
        averageSale,
        paymentBreakdown,
        itemCount,
        totalTax,
        totalDiscount,
      ];

  @override
  String toString() {
    return 'TransactionSummary{totalTransactions: $totalTransactions, totalSales: $totalSales}';
  }
}

class TransactionValidation extends Equatable {
  final bool isValid;
  final List<ValidationError> errors;
  final List<ValidationWarning> warnings;

  const TransactionValidation({
    required this.isValid,
    required this.errors,
    required this.warnings,
  });

  @override
  List<Object?> get props => [isValid, errors, warnings];
}

class ValidationError extends Equatable {
  final String field;
  final String message;
  final ValidationErrorCode code;

  const ValidationError({
    required this.field,
    required this.message,
    required this.code,
  });

  @override
  List<Object?> get props => [field, message, code];
}

class ValidationWarning extends Equatable {
  final String field;
  final String message;

  const ValidationWarning({
    required this.field,
    required this.message,
  });

  @override
  List<Object?> get props => [field, message];
}

enum ValidationErrorCode {
  requiredField,
  invalidFormat,
  invalidAmount,
  insufficientInventory,
  permissionDenied,
  businessRuleViolation,
}

class TransactionWithReceipt extends Equatable {
  final Transaction transaction;
  final Receipt receipt;

  const TransactionWithReceipt({
    required this.transaction,
    required this.receipt,
  });

  @override
  List<Object?> get props => [transaction, receipt];
}

class Receipt extends Equatable {
  final String id;
  final String transactionId;
  final String receiptNumber;
  final DateTime issuedAt;
  final String branchName;
  final String cashierName;
  final List<TransactionItem> items;
  final List<Payment> payments;
  final double subtotal;
  final double taxAmount;
  final double discountAmount;
  final double totalAmount;
  final double paidAmount;
  final double changeAmount;
  final String? customerName;
  final Map<String, dynamic>? metadata;

  const Receipt({
    required this.id,
    required this.transactionId,
    required this.receiptNumber,
    required this.issuedAt,
    required this.branchName,
    required this.cashierName,
    required this.items,
    required this.payments,
    required this.subtotal,
    required this.taxAmount,
    required this.discountAmount,
    required this.totalAmount,
    required this.paidAmount,
    required this.changeAmount,
    this.customerName,
    this.metadata,
  });

  @override
  List<Object?> get props => [
        id,
        transactionId,
        receiptNumber,
        issuedAt,
        branchName,
        cashierName,
        items,
        payments,
        subtotal,
        taxAmount,
        discountAmount,
        totalAmount,
        paidAmount,
        changeAmount,
        customerName,
        metadata,
      ];
}

class RefundItem extends Equatable {
  final String productId;
  final String productName;
  final double quantity;
  final double unitPrice;
  final double refundAmount;
  final String? reason;

  const RefundItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.refundAmount,
    this.reason,
  });

  @override
  List<Object?> get props => [productId, productName, quantity, unitPrice, refundAmount, reason];
}

class Discount extends Equatable {
  final String id;
  final String code;
  final String name;
  final String description;
  final DiscountType type;
  final double value;
  final double? minimumAmount;
  final int? maxUses;
  final int currentUses;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final bool isActive;
  final List<String> applicableProductIds;
  final List<String> applicableCategoryIds;

  const Discount({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.type,
    required this.value,
    this.minimumAmount,
    this.maxUses,
    this.currentUses = 0,
    this.validFrom,
    this.validUntil,
    this.isActive = true,
    this.applicableProductIds = const [],
    this.applicableCategoryIds = const [],
  });

  @override
  List<Object?> get props => [
        id,
        code,
        name,
        description,
        type,
        value,
        minimumAmount,
        maxUses,
        currentUses,
        validFrom,
        validUntil,
        isActive,
        applicableProductIds,
        applicableCategoryIds,
      ];

  bool get isValid => isActive && _isValidDateRange && _withinUsageLimit;

  bool get _isValidDateRange {
    final now = DateTime.now();
    if (validFrom != null && now.isBefore(validFrom!)) return false;
    if (validUntil != null && now.isAfter(validUntil!)) return false;
    return true;
  }

  bool get _withinUsageLimit => maxUses == null || currentUses < maxUses!;
}

enum DiscountType {
  percentage,
  fixedAmount,
  buyXGetY,
}

enum PaymentMethod {
  cash,
  creditCard,
  debitCard,
  mobilePayment,
  giftCard,
  storeCredit,
  check,
  external,
}