// order_detail_page.dart — Officer App
// ─────────────────────────────────────────────────────────────
// Officers can confirm draft orders and cancel draft/confirmed.
// Shipping, delivery, and mark-paid are admin-only actions.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/value_objects/order_status.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';
import '../widgets/order_status_badge.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Detail'),
        centerTitle: false,
      ),
      body: BlocConsumer<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            // Reload to reflect updated status
            final id = state.updatedItem?.id;
            if (id != null) {
              context.read<OrderBloc>().add(OrderLoadOneRequested(id));
            }
          }
          if (state is OrderFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is OrderLoading || state is OrderInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is OrderFailure) {
            return Center(child: Text(state.message));
          }
          if (state is OrderDetailLoaded) {
            return _OrderBody(item: state.item);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _OrderBody extends StatelessWidget {
  final OrderEntity item;
  const _OrderBody({required this.item});

  @override
  Widget build(BuildContext context) {
    final status = OrderStatusX.fromString(item.status);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Status banner ──────────────────────────────
          _StatusBanner(status: status, item: item),
          const SizedBox(height: 16),

          // ── Officer action bar ─────────────────────────
          _OfficerActionBar(item: item, status: status),
          if (_hasActions(status)) const SizedBox(height: 16),

          // ── Order Summary ──────────────────────────────
          _SectionCard(
            title: 'Order Summary',
            icon: Icons.receipt_long_outlined,
            children: [
              _Field(
                'Order No.',
                item.orderNumber.isNotEmpty ? item.orderNumber : item.id,
              ),
              if (item.customerId.isNotEmpty)
                _Field('Customer ID', item.customerId),
              _Field('Subtotal', 'TZS ${item.subtotal.toStringAsFixed(0)}'),
              if (item.shippingAmount > 0)
                _Field(
                  'Shipping',
                  'TZS ${item.shippingAmount.toStringAsFixed(0)}',
                ),
              _Field('Total', 'TZS ${item.total.toStringAsFixed(0)}'),
              _Field('Currency', item.currency),
              _Field('Status', status.displayName),
              _Field('Placed', _formatDate(item.createdAt)),
              // ── Officer who placed the order ─────────────
              if (item.createdByName != null && item.createdByName!.isNotEmpty)
                _Field('Placed by', item.createdByName!),
              if (item.confirmedAt != null)
                _Field('Confirmed', _formatDate(item.confirmedAt!)),
              if (item.cancelledAt != null)
                _Field('Cancelled', _formatDate(item.cancelledAt!)),
              if (item.paymentRef != null && item.paymentRef!.isNotEmpty)
                _Field('Payment Ref', item.paymentRef!),
              if (item.notes != null && item.notes!.isNotEmpty)
                _Field('Notes', item.notes!),
            ],
          ),
          const SizedBox(height: 16),

          // ── Order Items ────────────────────────────────
          _ItemsCard(items: item.items),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  bool _hasActions(OrderStatus s) =>
      s == OrderStatus.draft || s == OrderStatus.confirmed;

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}  '
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}';
}

// ── Officer action bar ───────────────────────────────────────

class _OfficerActionBar extends StatelessWidget {
  final OrderEntity item;
  final OrderStatus status;
  const _OfficerActionBar({required this.item, required this.status});

  @override
  Widget build(BuildContext context) {
    final canConfirm = status == OrderStatus.draft;
    final canCancel =
        status == OrderStatus.draft || status == OrderStatus.confirmed;

    if (!canConfirm && !canCancel) return const SizedBox.shrink();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Actions',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (canConfirm)
                  FilledButton.icon(
                    onPressed: () => _confirmOrder(context),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Confirm Order'),
                    style:
                        FilledButton.styleFrom(backgroundColor: Colors.green),
                  ),
                if (canCancel)
                  OutlinedButton.icon(
                    onPressed: () => _cancelOrder(context),
                    icon: const Icon(Icons.cancel_outlined, size: 18),
                    label: const Text('Cancel Order'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmOrder(BuildContext context) {
    final bloc = context.read<OrderBloc>();
    showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.green),
            SizedBox(width: 8),
            Text('Confirm Order'),
          ],
        ),
        content: const Text(
          'This will confirm the order and mark it as ready for processing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        bloc.add(OrderConfirmRequested(item.id));
      }
    });
  }

  void _cancelOrder(BuildContext context) {
    final bloc = context.read<OrderBloc>();
    showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: Colors.red),
            SizedBox(width: 8),
            Text('Cancel Order'),
          ],
        ),
        content: const Text(
          'This will cancel the order. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Back'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        bloc.add(OrderCancelRequested(item.id));
      }
    });
  }
}

// ── Status banner ────────────────────────────────────────────

class _StatusBanner extends StatelessWidget {
  final OrderStatus status;
  final OrderEntity item;
  const _StatusBanner({required this.status, required this.item});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final displayId = item.orderNumber.isNotEmpty
        ? item.orderNumber
        : '#${item.id.length >= 8 ? item.id.substring(0, 8).toUpperCase() : item.id.toUpperCase()}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: status.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: status.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_statusIcon(status), color: status.color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayId,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  _statusMessage(status),
                  style: TextStyle(
                    color: status.color,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          OrderStatusBadge(status: status),
        ],
      ),
    );
  }

  IconData _statusIcon(OrderStatus s) => switch (s) {
        OrderStatus.draft => Icons.edit_note_outlined,
        OrderStatus.confirmed => Icons.check_circle_outline,
        OrderStatus.shipped => Icons.local_shipping_outlined,
        OrderStatus.delivered => Icons.done_all_outlined,
        OrderStatus.cancelled => Icons.cancel_outlined,
      };

  String _statusMessage(OrderStatus s) => switch (s) {
        OrderStatus.draft => 'Pending confirmation',
        OrderStatus.confirmed => 'Confirmed — being prepared',
        OrderStatus.shipped => 'Shipped — on the way',
        OrderStatus.delivered => 'Delivered successfully',
        OrderStatus.cancelled => 'Order cancelled',
      };
}

// ── Items card ───────────────────────────────────────────────

class _ItemsCard extends StatelessWidget {
  final List<OrderItemEntity> items;
  const _ItemsCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory_2_outlined,
                    size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Order Items',
                  style: textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  '${items.length} item${items.length != 1 ? 's' : ''}',
                  style: textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            style: textTheme.bodySmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (item.variantName.isNotEmpty &&
                              item.variantName != 'Default')
                            Text(
                              item.variantName,
                              style: textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                    Text('x${item.quantity}', style: textTheme.bodySmall),
                    const SizedBox(width: 12),
                    Text(
                      'TZS ${item.subtotal.toStringAsFixed(0)}',
                      style: textTheme.bodySmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Total:',
                    style: textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: 8),
                Text(
                  'TZS ${items.fold(0.0, (sum, i) => sum + i.subtotal).toStringAsFixed(0)}',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Text(title,
                    style: textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;
  const _Field(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
