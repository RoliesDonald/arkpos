import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/transaction_model.dart';

/// Transaction state management with Riverpod
class TransactionState {
  final String? id;
  final String branchId;
  final String cashierId;
  final String? customerId;
  final String? customerName;
  final String status;
  final String syncStatus;
  final double subtotal;
  final double taxAmount;
  final double discountAmount;
  final double totalAmount;
  final double paidAmount;
  final double changeAmount;
  final List<TransactionItemModel> cartItems;
  final List<PaymentModel> payments;
  final String? currentShift;
  final bool isLoading;
  final String? error;

  const TransactionState({
    this.id,
    required this.branchId,
    required this.cashierId,
    this.customerId,
    this.customerName,
    this.status = 'pending',
    this.syncStatus = 'offline',
    this.subtotal = 0.0,
    this.taxAmount = 0.0,
    this.discountAmount = 0.0,
    this.totalAmount = 0.0,
    this.paidAmount = 0.0,
    this.changeAmount = 0.0,
    this.cartItems = const [],
    this.payments = const [],
    this.currentShift,
    this.isLoading = false,
    this.error,
  });

  TransactionState copyWith({
    String? id,
    String? branchId,
    String? cashierId,
    String? customerId,
    String? customerName,
    String? status,
    String? syncStatus,
    double? subtotal,
    double? taxAmount,
    double? discountAmount,
    double? totalAmount,
    double? paidAmount,
    double? changeAmount,
    List<TransactionItemModel>? cartItems,
    List<PaymentModel>? payments,
    String? currentShift,
    bool? isLoading,
    String? error,
  }) {
    return TransactionState(
      id: id ?? this.id,
      branchId: branchId ?? this.branchId,
      cashierId: cashierId ?? this.cashierId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      status: status ?? this.status,
      syncStatus: syncStatus ?? this.syncStatus,
      subtotal: subtotal ?? this.subtotal,
      taxAmount: taxAmount ?? this.taxAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      changeAmount: changeAmount ?? this.changeAmount,
      cartItems: cartItems ?? this.cartItems,
      payments: payments ?? this.payments,
      currentShift: currentShift ?? this.currentShift,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class TransactionNotifier extends StateNotifier<TransactionState> {
  TransactionNotifier() : super(const TransactionState(
    branchId: '',
    cashierId: '',
  ));

  void createTransaction({
    String? customerId,
    String? customerName,
    String? branchId,
    String? cashierId,
  }) {
    state = state.copyWith(
      id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
      branchId: branchId ?? 'default_branch',
      cashierId: cashierId ?? 'default_cashier',
      customerId: customerId,
      customerName: customerName,
      isLoading: true,
    );

    // Initialize with empty cart
    _clearCart();
  }

  void addProduct(dynamic product) {
    // Add product to cart logic
    final item = TransactionItemModel(
      id: 'item_${DateTime.now().millisecondsSinceEpoch}',
      localId: '1',
      transactionId: state.id ?? '',
      productId: product.id.toString(),
      productSku: product.sku ?? '',
      productName: product.name ?? 'Unknown Product',
      quantity: 1.0,
      unitPrice: (product.price ?? 0.0) * 100, // Convert to cents
      totalPrice: (product.price ?? 0.0) * 100, // Convert to cents
      itemType: TransactionItemType.product,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final updatedItems = [...state.cartItems, item];
    _recalculateTotals(updatedItems);
  }

  void updateItemQuantity(String itemId, double quantity) {
    final updatedItems = state.cartItems.map((item) {
      if (item.id == itemId) {
        return item.copyWith(
          quantity: quantity,
          totalPrice: (item.unitPrice * quantity).round(),
          updatedAt: DateTime.now(),
        );
      }
      return item;
    }).toList();

    _recalculateTotals(updatedItems);
  }

  void removeItem(String itemId) {
    final updatedItems = state.cartItems.where((item) => item.id != itemId).toList();
    _recalculateTotals(updatedItems);
  }

  void _clearCart() {
    state = state.copyWith(
      cartItems: [],
      payments: [],
      subtotal: 0.0,
      totalAmount: 0.0,
      taxAmount: 0.0,
      discountAmount: 0.0,
      paidAmount: 0.0,
      changeAmount: 0.0,
    );
  }

  void _recalculateTotals(List<TransactionItemModel> items) {
    final subtotal = items.fold<double>(0.0, (sum, item) => sum + (item.totalPrice / 100));
    final taxAmount = subtotal * 0.08; // 8% tax rate
    final totalAmount = subtotal + taxAmount;

    state = state.copyWith(
      cartItems: items,
      subtotal: subtotal,
      taxAmount: taxAmount,
      totalAmount: totalAmount,
    );
  }

  void searchProducts(String query) {
    // Implement product search logic
    state = state.copyWith(isLoading: false);
  }

  void updateCustomer(dynamic customer) {
    state = state.copyWith(
      customerId: customer.id?.toString(),
      customerName: customer.name,
    );
  }

  void addPayment(dynamic payment) {
    final paymentModel = PaymentModel(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      localId: '1',
      transactionId: state.id ?? '',
      paymentMethod: PaymentMethod.cash,
      amount: (payment.amount ?? 0) * 100, // Convert to cents
      currency: 'USD',
      status: PaymentStatus.completed,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final updatedPayments = [...state.payments, paymentModel];
    final totalPaid = updatedPayments.fold<double>(0.0, (sum, payment) => sum + (payment.amount / 100));
    final changeAmount = (totalPaid - state.totalAmount).clamp(0.0, double.infinity);

    state = state.copyWith(
      payments: updatedPayments,
      paidAmount: totalPaid,
      changeAmount: changeAmount,
    );
  }

  void applyDiscount(dynamic discount) {
    // Apply discount logic
    final discountAmount = (discount.amount ?? 0.0);
    final newTotalAmount = (state.totalAmount - discountAmount).clamp(0.0, double.infinity);

    state = state.copyWith(
      discountAmount: discountAmount,
      totalAmount: newTotalAmount,
    );
  }

  Future<dynamic> completeTransaction() async {
    try {
      state = state.copyWith(isLoading: true);

      // Simulate transaction completion
      await Future.delayed(const Duration(seconds: 2));

      // Create receipt
      final receipt = {
        'id': 'receipt_${DateTime.now().millisecondsSinceEpoch}',
        'transactionId': state.id,
        'receiptNumber': '${DateTime.now().millisecondsSinceEpoch}',
        'issuedAt': DateTime.now(),
        'items': state.cartItems,
        'payments': state.payments,
        'totalAmount': state.totalAmount,
        'paidAmount': state.paidAmount,
        'changeAmount': state.changeAmount,
      };

      // Reset state for new transaction
      _createNewTransaction();

      state = state.copyWith(isLoading: false);

      return receipt;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: error.toString(),
      );
      rethrow;
    }
  }

  void _createNewTransaction() {
    state = const TransactionState(
      branchId: 'default_branch',
      cashierId: 'default_cashier',
    );
  }
}

// Provider
final transactionProvider = StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  return TransactionNotifier();
});

// Connectivity provider (placeholder)
final connectivityProvider = Provider<ConnectivityState>((ref) {
  return const ConnectivityState(isConnected: true);
});

// Current user provider (placeholder)
final currentUserProvider = Provider<UserState>((ref) {
  return const UserState(
    id: 'user_1',
    name: 'Demo Cashier',
    currentBranchName: 'Main Branch',
  );
});

// Supporting classes
class ConnectivityState {
  final bool isConnected;
  const ConnectivityState({required this.isConnected});
}

class UserState {
  final String id;
  final String name;
  final String? currentBranchName;
  const UserState({
    required this.id,
    required this.name,
    this.currentBranchName,
  });
}