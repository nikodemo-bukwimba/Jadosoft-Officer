// order_card.dart — Jado Lite customer app
import 'package:flutter/material.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/value_objects/order_status.dart';
import 'order_status_badge.dart';

class OrderCard extends StatelessWidget {
  final OrderEntity item;
  final VoidCallback onTap;

  const OrderCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = OrderStatusX.fromString(item.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: status.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.receipt_long_outlined,
              color: status.color, size: 20),
        ),
        title: Text(
          item.orderNumber.isNotEmpty ? item.orderNumber : '#${item.id.substring(0, 8).toUpperCase()}',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${item.items.length} item${item.items.length != 1 ? 's' : ''} · TZS ${item.total.toStringAsFixed(0)}',
        ),
        trailing: OrderStatusBadge(
          status: status,
          compact: true,
        ),
      ),
    );
  }
}