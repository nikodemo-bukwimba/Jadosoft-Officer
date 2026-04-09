// order_detail_page.dart — Jado Lite Customer App
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/routes/app_router.dart';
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
              SnackBar(content: Text(state.message)),
            );
            final reloadId = state.updatedItem?.id;
            if (reloadId != null) {
              context.read<OrderBloc>().add(OrderLoadOneRequested(reloadId));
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
          _StatusBanner(status: status, item: item),
          const SizedBox(height: 16),
          _CustomerActionBar(item: item, status: status),
          const SizedBox(height: 16),

          // Order Summary
          _SectionCard(
            title: 'Order Summary',
            icon: Icons.receipt_long_outlined,
            children: [
              _Field('Order No.', item.orderNumber.isNotEmpty ? item.orderNumber : item.id),
              _Field('Subtotal', 'TZS ${item.subtotal.toStringAsFixed(0)}'),
              if (item.shippingAmount > 0)
                _Field('Shipping', 'TZS ${item.shippingAmount.toStringAsFixed(0)}'),
              _Field('Total', 'TZS ${item.total.toStringAsFixed(0)}'),
              _Field('Currency', item.currency),
              _Field('Status', status.displayName),
              _Field('Placed', _formatDate(item.createdAt)),
              if (item.confirmedAt != null)
                _Field('Confirmed', _formatDate(item.confirmedAt!)),
              if (item.notes != null && item.notes!.isNotEmpty)
                _Field('Notes', item.notes!),
            ],
          ),
          const SizedBox(height: 16),

          // Order Items
          _ItemsCard(items: item.items),
          const SizedBox(height: 16),

          // Payments link
          OutlinedButton.icon(
            icon: const Icon(Icons.payments_outlined, size: 18),
            label: const Text('View Payment History'),
            onPressed: () => context.push(AppRouter.paymentList),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.day}/${dt.month}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

// ── Customer action bar ──────────────────────────────────────

class _CustomerActionBar extends StatelessWidget {
  final OrderEntity item;
  final OrderStatus status;
  const _CustomerActionBar({required this.item, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.confirmed) {
      return const _ConfirmedInfoBanner();
    }
    if (status == OrderStatus.shipped) {
      return _ConfirmDeliveryButton(orderId: item.id);
    }
    return const SizedBox.shrink();
  }
}

class _ConfirmedInfoBanner extends StatelessWidget {
  const _ConfirmedInfoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_outlined, color: Colors.green, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment confirmed — order is being prepared',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.green.shade800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your order has been paid and is now with our team. '
                  'You will be notified once it is shipped.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.green.shade700,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmDeliveryButton extends StatelessWidget {
  final String orderId;
  const _ConfirmDeliveryButton({required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_shipping_outlined,
                  size: 16, color: Colors.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your order has been shipped! Tap below once you have received your items.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.orange.shade800,
                      ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          icon: const Icon(Icons.done_all_outlined, size: 18),
          label: const Text('Confirm Delivery'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () => _confirmDelivery(context),
        ),
      ],
    );
  }

  void _confirmDelivery(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Delivery?'),
        content: const Text(
          'Please confirm that you have received all items in this order.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            child: const Text('Not Yet'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Colors.green),
            icon: const Icon(Icons.done_all, size: 18),
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
              context.read<OrderBloc>().add(OrderDeliverRequested(orderId));
            },
            label: const Text('Yes, Received'),
          ),
        ],
      ),
    );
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
        : '#${item.id.substring(0, 8).toUpperCase()}';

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
        OrderStatus.draft => 'Pending payment',
        OrderStatus.confirmed => 'Payment received — being prepared',
        OrderStatus.shipped => 'On the way to you',
        OrderStatus.delivered => 'Delivered — thank you!',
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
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
                              style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      'x${item.quantity}',
                      style: textTheme.bodySmall,
                    ),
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
            width: 100,
            child: Text(label,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(value,
                style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}