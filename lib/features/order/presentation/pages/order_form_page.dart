// order_form_page.dart
// ─────────────────────────────────────────────────────────────
// Jado Lite — Customer App
// Order creation — customer places their own order.
// No customer selector — order is tied to the logged-in user.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../enums/order_form_node.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';
import '../../domain/usecases/create_order_usecase.dart';
import '../../../product/data/datasources/product_mock_datasource.dart';
import '../../../product/data/models/product_model.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_state.dart';

class OrderFormPage extends StatefulWidget {
  final OrderFormNode mode;
  final String? id;

  const OrderFormPage({super.key, this.mode = OrderFormNode.create, this.id});

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _paymentRefController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isSubmitting = false;
  bool _loadingProducts = true;

  List<ProductModel> _products = [];
  final List<_OrderLineItem> _lineItems = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final products = await ProductMockDataSource().getAll();
    if (mounted) {
      setState(() {
        _products = products
            .cast<ProductModel>()
            .where((p) => p.isAvailable && p.status != 'archived')
            .toList();
        _loadingProducts = false;
      });
    }
  }

  double get _calculatedTotal =>
      _lineItems.fold(0.0, (sum, e) => sum + e.product.price * e.quantity);

  @override
  void dispose() {
    _paymentRefController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Place Order'),
        centerTitle: false,
      ),
      body: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderOperationSuccess) {
            setState(() => _isSubmitting = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Order placed successfully!'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop();
          }
          if (state is OrderFailure) {
            setState(() => _isSubmitting = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: theme.colorScheme.error,
              ),
            );
          }
        },
        child: _loadingProducts
            ? const Center(child: CircularProgressIndicator())
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ── Order Items ──────────────────────
                          _SectionHeader(
                            label: 'Order Items',
                            icon: Icons.medication_outlined,
                            trailing: TextButton.icon(
                              onPressed: _addProduct,
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Add Product'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (_lineItems.isEmpty)
                            _EmptyItemsPlaceholder(onAdd: _addProduct)
                          else
                            _buildItemsList(theme),

                          const SizedBox(height: 24),

                          // ── Payment Reference ─────────────────
                          _SectionHeader(
                            label: 'Payment',
                            icon: Icons.payments_outlined,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Enter your M-Pesa or Airtel Money reference '
                            'to auto-confirm your order.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _paymentRefController,
                            decoration: const InputDecoration(
                              labelText: 'M-Pesa / Airtel Reference (optional)',
                              hintText: 'e.g. MPESA-2024-001',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.tag),
                            ),
                            textCapitalization: TextCapitalization.characters,
                          ),

                          const SizedBox(height: 16),

                          // ── Notes ─────────────────────────────
                          TextFormField(
                            controller: _notesController,
                            decoration: const InputDecoration(
                              labelText: 'Order Notes (optional)',
                              hintText: 'Any special instructions...',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.note_outlined),
                            ),
                            maxLines: 2,
                          ),

                          const SizedBox(height: 24),

                          // ── Total ─────────────────────────────
                          if (_lineItems.isNotEmpty) ...[
                            _TotalCard(
                              total: _calculatedTotal,
                              theme: theme,
                            ),
                            const SizedBox(height: 24),
                          ],

                          // ── Submit ────────────────────────────
                          FilledButton(
                            onPressed: _isSubmitting ? null : _submit,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Place Order'),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  // ── Items list ─────────────────────────────────────────────

  Widget _buildItemsList(ThemeData theme) {
    return Column(
      children: [
        ..._lineItems.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return _LineItemRow(
            item: item,
            theme: theme,
            onRemove: () => setState(() => _lineItems.removeAt(i)),
            onQtyChanged: (qty) =>
                setState(() => _lineItems[i].quantity = qty),
          );
        }),
        const Divider(height: 24),
      ],
    );
  }

  // ── Add product: list sheet → qty dialog ──────────────────

  Future<void> _addProduct() async {
    final alreadyAdded = _lineItems.map((e) => e.product.id).toSet();
    final available =
        _products.where((p) => !alreadyAdded.contains(p.id)).toList();

    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All available products have been added'),
        ),
      );
      return;
    }

    final picked = await showModalBottomSheet<ProductModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ProductListSheet(products: available),
    );

    if (picked == null || !mounted) return;

    final qty = await _showQtyDialog(picked);
    if (qty == null || !mounted) return;

    setState(
      () => _lineItems.add(_OrderLineItem(product: picked, quantity: qty)),
    );
  }

  Future<int?> _showQtyDialog(ProductModel product) {
    int qty = 1;
    return showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'TZS ${product.price.toStringAsFixed(0)} per unit',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.outlined(
                    icon: const Icon(Icons.remove),
                    onPressed: qty > 1 ? () => setS(() => qty--) : null,
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 56,
                    child: Text(
                      '$qty',
                      textAlign: TextAlign.center,
                      style:
                          Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    icon: const Icon(Icons.add),
                    onPressed: qty < 999 ? () => setS(() => qty++) : null,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Total: TZS ${(product.price * qty).toStringAsFixed(0)}',
                style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(ctx).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(ctx, rootNavigator: true).pop(null),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(ctx, rootNavigator: true).pop(qty),
              child: const Text('Add to Order'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Submit ─────────────────────────────────────────────────

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_lineItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one product to your order'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Get logged-in customer ID from auth state
    final authState = context.read<AuthBloc>().state;
    final customerId = authState is AuthAuthenticated
        ? authState.activeSession.user.id
        : 'guest';

    final items = _lineItems
        .map((e) => {
              'productId': e.product.id,
              'name': e.product.name,
              'unitPrice': e.product.price,
              'qty': e.quantity,
              'subtotal': e.product.price * e.quantity,
            })
        .toList();

    context.read<OrderBloc>().add(
          OrderCreateRequested(
            CreateOrderParams(
              customerId: customerId,
              items: items,
              total: _calculatedTotal,
              paymentRef: _paymentRefController.text.trim().isEmpty
                  ? null
                  : _paymentRefController.text.trim(),
            ),
          ),
        );
  }
}

// ── Internal model ─────────────────────────────────────────

class _OrderLineItem {
  final ProductModel product;
  int quantity;
  _OrderLineItem({required this.product, required this.quantity});
}

// ── Section header ──────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget? trailing;

  const _SectionHeader({
    required this.label,
    required this.icon,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.primary,
          ),
        ),
        if (trailing != null) ...[const Spacer(), trailing!],
      ],
    );
  }
}

// ── Empty items placeholder ─────────────────────────────────

class _EmptyItemsPlaceholder extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyItemsPlaceholder({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(
            Icons.add_shopping_cart_outlined,
            size: 40,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            'No products added yet',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Product'),
          ),
        ],
      ),
    );
  }
}

// ── Line item row ───────────────────────────────────────────

class _LineItemRow extends StatelessWidget {
  final _OrderLineItem item;
  final ThemeData theme;
  final VoidCallback onRemove;
  final ValueChanged<int> onQtyChanged;

  const _LineItemRow({
    required this.item,
    required this.theme,
    required this.onRemove,
    required this.onQtyChanged,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = item.product.price * item.quantity;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'TZS ${item.product.price.toStringAsFixed(0)} × '
                  '${item.quantity} = TZS ${subtotal.toStringAsFixed(0)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _QtyStepper(value: item.quantity, onChanged: onQtyChanged),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: onRemove,
            color: theme.colorScheme.error,
            style: IconButton.styleFrom(
              minimumSize: const Size(32, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Qty stepper ─────────────────────────────────────────────

class _QtyStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const _QtyStepper({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(
            icon: Icons.remove,
            onTap: value > 1 ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 32,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          _StepBtn(
            icon: Icons.add,
            onTap: value < 999 ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _StepBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null
              ? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4)
              : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

// ── Total card ──────────────────────────────────────────────

class _TotalCard extends StatelessWidget {
  final double total;
  final ThemeData theme;
  const _TotalCard({required this.total, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Text(
            'Order Total',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            'TZS ${total.toStringAsFixed(0)}',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Product list sheet ──────────────────────────────────────

class _ProductListSheet extends StatelessWidget {
  final List<ProductModel> products;
  const _ProductListSheet({required this.products});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (ctx, scrollController) => Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            child: Text(
              'Select Product',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: products.length,
              itemBuilder: (_, i) {
                final p = products[i];
                return ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.medication_outlined,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(p.name),
                  subtitle: Text(
                      'TZS ${p.price.toStringAsFixed(0)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(ctx).pop(p),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}