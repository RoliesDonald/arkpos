class TransactionItem {
  final String id;
  final int localId;
  final String transactionId;
  final String productId;
  final String productSku;
  final String productName;
  final String? productDescription;
  final double quantity;
  final double unitPrice;
  final double totalPrice;
  final double discountAmount;
  final double taxAmount;
  final double stockBefore;
  final double stockAfter;
  final String? stockLocation;
  final TransactionItemType itemType;
  final String? reasonCode;
  final String? notes;
  final String? serialNumber;
  final String? batchNumber;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? metadata;

  const TransactionItem({
    required this.id,
    required this.localId,
    required this.transactionId,
    required this.productId,
    required this.productSku,
    required this.productName,
    this.productDescription,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.discountAmount,
    required this.taxAmount,
    required this.stockBefore,
    required this.stockAfter,
    this.stockLocation,
    required this.itemType,
    this.reasonCode,
    this.notes,
    this.serialNumber,
    this.batchNumber,
    required this.createdAt,
    required this.updatedAt,
    this.metadata,
  });

  TransactionItem copyWith({
    String? id,
    int? localId,
    String? transactionId,
    String? productId,
    String? productSku,
    String? productName,
    String? productDescription,
    double? quantity,
    double? unitPrice,
    double? totalPrice,
    double? discountAmount,
    double? taxAmount,
    double? stockBefore,
    double? stockAfter,
    String? stockLocation,
    TransactionItemType? itemType,
    String? reasonCode,
    String? notes,
    String? serialNumber,
    String? batchNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      localId: localId ?? this.localId,
      transactionId: transactionId ?? this.transactionId,
      productId: productId ?? this.productId,
      productSku: productSku ?? this.productSku,
      productName: productName ?? this.productName,
      productDescription: productDescription ?? this.productDescription,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      discountAmount: discountAmount ?? this.discountAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      stockBefore: stockBefore ?? this.stockBefore,
      stockAfter: stockAfter ?? this.stockAfter,
      stockLocation: stockLocation ?? this.stockLocation,
      itemType: itemType ?? this.itemType,
      reasonCode: reasonCode ?? this.reasonCode,
      notes: notes ?? this.notes,
      serialNumber: serialNumber ?? this.serialNumber,
      batchNumber: batchNumber ?? this.batchNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'TransactionItem{id: $id, productName: $productName, quantity: $quantity, totalPrice: $totalPrice}';
  }

  bool get isProduct => itemType == TransactionItemType.product;
  bool get isService => itemType == TransactionItemType.service;
  bool get isDiscount => itemType == TransactionItemType.discount;
  bool get isFee => itemType == TransactionItemType.fee;

  double get effectivePrice => unitPrice - discountAmount;
  double get totalTax => taxAmount * quantity;
}

enum TransactionItemType {
  product,
  service,
  discount,
  fee,
  surcharge,
  tax,
}