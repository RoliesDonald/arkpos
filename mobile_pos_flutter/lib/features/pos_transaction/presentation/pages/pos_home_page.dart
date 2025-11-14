import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction/transaction_cart.dart';
import '../widgets/transaction/payment_selector.dart';
import '../widgets/inventory/product_search.dart';
import '../widgets/common/connectivity_banner.dart';
import '../widgets/common/loading_widget.dart';

/// Main POS Interface Page
/// Central hub for processing transactions with product search, cart management, and payment processing
class PosHomePage extends ConsumerStatefulWidget {
  const PosHomePage({super.key});

  @override
  ConsumerState<PosHomePage> createState() => _PosHomePageState();
}

class _PosHomePageState extends ConsumerState<PosHomePage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionState = ref.watch(transactionProvider);
    final connectivityState = ref.watch(connectivityProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ARKPOS Mobile',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (currentUser?.currentBranchName != null)
              Text(
                currentUser!.currentBranchName!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0,
        actions: [
          // Sync status indicator
          IconButton(
            onPressed: () => _showSyncStatus(context),
            icon: Badge(
              label: Text(
                connectivityState.isConnected ? '✓' : '!',
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
              child: Icon(
                connectivityState.isConnected ? Icons.sync : Icons.sync_problem,
                color: Colors.white,
              ),
            ),
            tooltip: connectivityState.isConnected ? 'Online - Synced' : 'Offline - Local Mode',
          ),

          // Inventory management
          IconButton(
            onPressed: () => _navigateToInventory(context),
            icon: const Icon(Icons.inventory, color: Colors.white),
            tooltip: 'Inventory Management',
          ),

          // Reports
          IconButton(
            onPressed: () => _navigateToReports(context),
            icon: const Icon(Icons.analytics, color: Colors.white),
            tooltip: 'Reports',
          ),

          // Settings menu
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(context, ref, value),
            icon: const Icon(Icons.more_vert, color: Colors.white),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'shift',
                child: ListTile(
                  leading: Icon(Icons.work, color: Colors.grey[700]),
                  title: Text('Shift Management'),
                  dense: true,
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  leading: Icon(Icons.settings, color: Colors.grey[700]),
                  title: Text('Settings'),
                  dense: true,
                ),
              ),
              const PopupMenuItem(
                value: 'help',
                child: ListTile(
                  leading: Icon(Icons.help, color: Colors.grey[700]),
                  title: Text('Help & Support'),
                  dense: true,
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout, color: Colors.red),
                  title: Text('Logout', style: TextStyle(color: Colors.red)),
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Connectivity status banner
          ConnectivityBanner(status: connectivityState),

          // Quick action buttons
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).dividerColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                // Quick sale buttons
                Expanded(
                  child: Row(
                    children: [
                      _buildQuickActionButton(
                        context,
                        icon: Icons.receipt_long,
                        label: 'New Sale',
                        onPressed: () => _startNewSale(),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      _buildQuickActionButton(
                        context,
                        icon: Icons.payment,
                        label: 'Quick Pay',
                        onPressed: () => _quickPayment(),
                        color: Colors.green,
                      ),
                      const SizedBox(width: 12),
                      _buildQuickActionButton(
                        context,
                        icon: Icons.history,
                        label: 'Recent',
                        onPressed: () => _showRecentSales(),
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),

                // Current shift info
                if (transactionState.currentShift != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.work_outline,
                          size: 16,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Shift: ${transactionState.currentShift?.name ?? 'Active'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Main content area
          Expanded(
            child: transactionState.isLoading
                ? const LoadingWidget(message: 'Loading POS system...')
                : _buildMainContent(context, ref, transactionState),
          ),
        ],
      ),

      // Floating action buttons
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: transactionState.cartItems.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _showCheckoutDialog(context, ref),
              icon: const Icon(Icons.shopping_cart_checkout),
              label: Text('Checkout (${transactionState.cartItems.length})'),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            )
          : FloatingActionButton(
              onPressed: () => _startNewSale(),
              child: const Icon(Icons.add_shopping_cart),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            border: Border.all(color: color.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: color,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(
    BuildContext context,
    WidgetRef ref,
    TransactionState transactionState,
  ) {
    return transactionState.cartItems.isEmpty
        ? _buildEmptyCartView(context, ref)
        : _buildActiveTransactionView(context, ref, transactionState);
  }

  Widget _buildEmptyCartView(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            decoration: InputDecoration(
              hintText: 'Search products by name, SKU, or barcode...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: () => _scanBarcode(context),
                icon: const Icon(Icons.qr_code_scanner),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onChanged: (query) => _performSearch(context, ref, query),
            onSubmitted: (query) => _performSearch(context, ref, query),
          ),
        ),

        // Product suggestions
        Expanded(
          child: ProductSearchWidget(
            onProductSelected: (product) => _addProductToCart(context, ref, product),
            onBarcodeScanned: (barcode) => _handleBarcodeScan(context, ref, barcode),
          ),
        ),

        // Empty state message
        if (_searchController.text.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Cart is empty',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Search for products or scan barcodes to get started',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildQuickTip(context, Icons.search, 'Search by product name or SKU'),
                      _buildQuickTip(context, Icons.qr_code_scanner, 'Scan product barcodes'),
                      _buildQuickTip(context, Icons.category, 'Browse product categories'),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActiveTransactionView(
    BuildContext context,
    WidgetRef ref,
    TransactionState transactionState,
  ) {
    return Column(
      children: [
        // Transaction cart
        Expanded(
          flex: 2,
          child: TransactionCart(
            transaction: transactionState,
            onItemUpdated: (itemId, quantity) => _updateCartItem(context, ref, itemId, quantity),
            onItemRemoved: (itemId) => _removeCartItem(context, ref, itemId),
            onDiscountApplied: (discount) => _applyDiscount(context, ref, discount),
            onCustomerUpdated: (customer) => _updateCustomer(context, ref, customer),
          ),
        ),

        // Payment section
        Expanded(
          flex: 1,
          child: PaymentSelector(
            transaction: transactionState,
            onPaymentAdded: (payment) => _addPayment(context, ref, payment),
            onCheckout: () => _showCheckoutDialog(context, ref),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickTip(BuildContext context, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _startNewSale() {
    ref.read(transactionProvider.notifier).createTransaction();
    _searchFocusNode.requestFocus();
  }

  void _quickPayment() {
    // Implement quick payment for common amounts
    _showQuickPaymentDialog();
  }

  void _showRecentSales() {
    // Navigate to recent sales screen
    _navigateToRecentSales();
  }

  void _scanBarcode(BuildContext context) {
    // Implement barcode scanner
    _showBarcodeScanner(context);
  }

  void _performSearch(BuildContext context, WidgetRef ref, String query) {
    if (query.isNotEmpty) {
      ref.read(transactionProvider.notifier).searchProducts(query);
    }
  }

  void _handleBarcodeScan(BuildContext context, WidgetRef ref, String barcode) {
    ref.read(transactionProvider.notifier).searchProducts(barcode);
  }

  void _addProductToCart(BuildContext context, WidgetRef ref, dynamic product) {
    ref.read(transactionProvider.notifier).addProduct(product);
  }

  void _updateCartItem(BuildContext context, WidgetRef ref, String itemId, double quantity) {
    ref.read(transactionProvider.notifier).updateItemQuantity(itemId, quantity);
  }

  void _removeCartItem(BuildContext context, WidgetRef ref, String itemId) {
    ref.read(transactionProvider.notifier).removeItem(itemId);
  }

  void _applyDiscount(BuildContext context, WidgetRef ref, dynamic discount) {
    ref.read(transactionProvider.notifier).applyDiscount(discount);
  }

  void _updateCustomer(BuildContext context, WidgetRef ref, dynamic customer) {
    ref.read(transactionProvider.notifier).updateCustomer(customer);
  }

  void _addPayment(BuildContext context, WidgetRef ref, dynamic payment) {
    ref.read(transactionProvider.notifier).addPayment(payment);
  }

  void _showCheckoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _buildCheckoutDialog(context, ref),
    );
  }

  Widget _buildCheckoutDialog(BuildContext context, WidgetRef ref) {
    return AlertDialog(
      title: const Text('Complete Transaction'),
      content: const Text('Are you ready to complete this transaction?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            _completeTransaction(context, ref);
          },
          child: const Text('Complete'),
        ),
      ],
    );
  }

  void _completeTransaction(BuildContext context, WidgetRef ref) {
    ref.read(transactionProvider.notifier).completeTransaction().then((result) {
      if (result != null) {
        _showReceipt(context, result);
      }
    }).catchError((error) {
      _showError(context, error.toString());
    });
  }

  void _showReceipt(BuildContext context, dynamic receipt) {
    showDialog(
      context: context,
      builder: (context) => _buildReceiptDialog(context, receipt),
    );
  }

  Widget _buildReceiptDialog(BuildContext context, dynamic receipt) {
    return AlertDialog(
      title: const Text('Transaction Complete'),
      content: const Text('Transaction completed successfully!'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            _printReceipt(receipt);
          },
          child: const Text('Print Receipt'),
        ),
      ],
    );
  }

  void _printReceipt(dynamic receipt) {
    // Implement receipt printing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Printing receipt...')),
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

  void _showSyncStatus(BuildContext context) {
    // Show sync status dialog
  }

  void _navigateToInventory(BuildContext context) {
    // Navigate to inventory management
  }

  void _navigateToReports(BuildContext context) {
    // Navigate to reports
  }

  void _navigateToRecentSales() {
    // Navigate to recent sales
  }

  void _showQuickPaymentDialog() {
    // Show quick payment dialog
  }

  void _showBarcodeScanner(BuildContext context) {
    // Show barcode scanner
  }

  void _handleMenuAction(BuildContext context, WidgetRef ref, String action) {
    switch (action) {
      case 'shift':
        _navigateToShiftManagement();
        break;
      case 'settings':
        _navigateToSettings();
        break;
      case 'help':
        _navigateToHelp();
        break;
      case 'logout':
        _logout();
        break;
    }
  }

  void _navigateToShiftManagement() {
    // Navigate to shift management
  }

  void _navigateToSettings() {
    // Navigate to settings
  }

  void _navigateToHelp() {
    // Navigate to help
  }

  void _logout() {
    // Implement logout
  }
}