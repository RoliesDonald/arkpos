class Payment {
  final String id;
  final int localId;
  final String transactionId;
  final PaymentType paymentType;
  final PaymentMethod paymentMethod;
  final double amount;
  final String currency;
  final PaymentStatus status;
  final String? authorizationCode;
  final String? transactionReference;
  final String? gatewayResponse;
  final String? cardLastFour;
  final CardType? cardType;
  final String? cardExpiry;
  final double? cashTendered;
  final double? cashChange;
  final String? cashDrawerId;
  final String? refundReason;
  final String? originalPaymentId;
  final DateTime? refundedAt;
  final DateTime? processedAt;
  final String? processorId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? metadata;

  const Payment({
    required this.id,
    required this.localId,
    required this.transactionId,
    required this.paymentType,
    required this.paymentMethod,
    required this.amount,
    required this.currency,
    required this.status,
    this.authorizationCode,
    this.transactionReference,
    this.gatewayResponse,
    this.cardLastFour,
    this.cardType,
    this.cardExpiry,
    this.cashTendered,
    this.cashChange,
    this.cashDrawerId,
    this.refundReason,
    this.originalPaymentId,
    this.refundedAt,
    this.processedAt,
    this.processorId,
    required this.createdAt,
    required this.updatedAt,
    this.metadata,
  });

  Payment copyWith({
    String? id,
    int? localId,
    String? transactionId,
    PaymentType? paymentType,
    PaymentMethod? paymentMethod,
    double? amount,
    String? currency,
    PaymentStatus? status,
    String? authorizationCode,
    String? transactionReference,
    String? gatewayResponse,
    String? cardLastFour,
    CardType? cardType,
    String? cardExpiry,
    double? cashTendered,
    double? cashChange,
    String? cashDrawerId,
    String? refundReason,
    String? originalPaymentId,
    DateTime? refundedAt,
    DateTime? processedAt,
    String? processorId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return Payment(
      id: id ?? this.id,
      localId: localId ?? this.localId,
      transactionId: transactionId ?? this.transactionId,
      paymentType: paymentType ?? this.paymentType,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      authorizationCode: authorizationCode ?? this.authorizationCode,
      transactionReference: transactionReference ?? this.transactionReference,
      gatewayResponse: gatewayResponse ?? this.gatewayResponse,
      cardLastFour: cardLastFour ?? this.cardLastFour,
      cardType: cardType ?? this.cardType,
      cardExpiry: cardExpiry ?? this.cardExpiry,
      cashTendered: cashTendered ?? this.cashTendered,
      cashChange: cashChange ?? this.cashChange,
      cashDrawerId: cashDrawerId ?? this.cashDrawerId,
      refundReason: refundReason ?? this.refundReason,
      originalPaymentId: originalPaymentId ?? this.originalPaymentId,
      refundedAt: refundedAt ?? this.refundedAt,
      processedAt: processedAt ?? this.processedAt,
      processorId: processorId ?? this.processorId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Payment &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Payment{id: $id, paymentMethod: $paymentMethod, amount: $amount, status: $status}';
  }

  bool get isPending => status == PaymentStatus.pending;
  bool get isCompleted => status == PaymentStatus.completed;
  bool get isFailed => status == PaymentStatus.failed;
  bool get isCancelled => status == PaymentStatus.cancelled;
  bool get isRefunded => status == PaymentStatus.refunded;

  bool get isSale => paymentType == PaymentType.sale;
  bool get isRefund => paymentType == PaymentType.refund;
  bool get isPreauth => paymentType == PaymentType.preauth;

  bool get isCash => paymentMethod == PaymentMethod.cash;
  bool get isCard => paymentMethod == PaymentMethod.creditCard || paymentMethod == PaymentMethod.debitCard;
  bool get isMobile => paymentMethod == PaymentMethod.mobilePayment;
  bool get isGiftCard => paymentMethod == PaymentMethod.giftCard;
  bool get isStoreCredit => paymentMethod == PaymentMethod.storeCredit;

  bool get hasCardInfo => cardLastFour != null && cardType != null;
  bool get hasCashInfo => cashTendered != null && cashChange != null;
  bool get hasRefundInfo => refundReason != null && originalPaymentId != null;
}

enum PaymentType {
  sale,
  refund,
  preauth,
  capture,
  void_,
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

enum PaymentStatus {
  pending,
  completed,
  failed,
  cancelled,
  refunded,
}

enum CardType {
  visa,
  mastercard,
  americanExpress,
  discover,
  jcb,
  dinersClub,
  unionPay,
  maestro,
  unknown,
}

class PaymentDetails {
  final String? cardLastFour;
  final CardType? cardType;
  final String? cardExpiry;
  final String? authorizationCode;
  final String? transactionReference;
  final double? cashTendered;
  final double? cashChange;
  final String? cashDrawerId;
  final String? mobilePaymentMethod;
  final String? giftCardNumber;
  final String? checkNumber;

  const PaymentDetails({
    this.cardLastFour,
    this.cardType,
    this.cardExpiry,
    this.authorizationCode,
    this.transactionReference,
    this.cashTendered,
    this.cashChange,
    this.cashDrawerId,
    this.mobilePaymentMethod,
    this.giftCardNumber,
    this.checkNumber,
  });

  PaymentDetails copyWith({
    String? cardLastFour,
    CardType? cardType,
    String? cardExpiry,
    String? authorizationCode,
    String? transactionReference,
    double? cashTendered,
    double? cashChange,
    String? cashDrawerId,
    String? mobilePaymentMethod,
    String? giftCardNumber,
    String? checkNumber,
  }) {
    return PaymentDetails(
      cardLastFour: cardLastFour ?? this.cardLastFour,
      cardType: cardType ?? this.cardType,
      cardExpiry: cardExpiry ?? this.cardExpiry,
      authorizationCode: authorizationCode ?? this.authorizationCode,
      transactionReference: transactionReference ?? this.transactionReference,
      cashTendered: cashTendered ?? this.cashTendered,
      cashChange: cashChange ?? this.cashChange,
      cashDrawerId: cashDrawerId ?? this.cashDrawerId,
      mobilePaymentMethod: mobilePaymentMethod ?? this.mobilePaymentMethod,
      giftCardNumber: giftCardNumber ?? this.giftCardNumber,
      checkNumber: checkNumber ?? this.checkNumber,
    );
  }
}

class CashDrawer {
  final String id;
  final String branchId;
  final String name;
  final double openingBalance;
  final double currentBalance;
  final double expectedAmount;
  final double? actualAmount;
  final double? variance;
  final CashDrawerStatus status;
  final String? cashierId;
  final String? shiftId;
  final DateTime? openedAt;
  final DateTime? closedAt;
  final List<String> transactionIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? metadata;

  const CashDrawer({
    required this.id,
    required this.branchId,
    required this.name,
    required this.openingBalance,
    required this.currentBalance,
    required this.expectedAmount,
    this.actualAmount,
    this.variance,
    required this.status,
    this.cashierId,
    this.shiftId,
    this.openedAt,
    this.closedAt,
    this.transactionIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.metadata,
  });

  bool get isOpen => status == CashDrawerStatus.open;
  bool get isClosed => status == CashDrawerStatus.closed;
  bool get hasVariance => variance != null && variance != 0.0;

  double get calculatedVariance => (actualAmount ?? currentBalance) - expectedAmount;
}

enum CashDrawerStatus {
  opening,
  open,
  closing,
  closed,
  reconciled,
}

class Shift {
  final String id;
  final String branchId;
  final String name;
  final String? cashierId;
  final DateTime startTime;
  final DateTime? endTime;
  final double openingFloat;
  final double closingFloat;
  final ShiftStatus status;
  final List<String> transactionIds;
  final List<String> cashDrawerIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? metadata;

  const Shift({
    required this.id,
    required this.branchId,
    required this.name,
    this.cashierId,
    required this.startTime,
    this.endTime,
    required this.openingFloat,
    required this.closingFloat,
    required this.status,
    this.transactionIds = const [],
    this.cashDrawerIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.metadata,
  });

  bool get isActive => status == ShiftStatus.active;
  bool get isCompleted => status == ShiftStatus.completed;
  bool get isStarted => status == ShiftStatus.started;

  Duration? get duration {
    if (endTime == null) return null;
    return endTime!.difference(startTime);
  }
}

enum ShiftStatus {
  scheduled,
  started,
  active,
  ended,
  completed,
  cancelled,
}