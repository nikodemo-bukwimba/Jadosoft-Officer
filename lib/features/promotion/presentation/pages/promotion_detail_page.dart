// promotion_detail_page.dart
// ─────────────────────────────────────────────────────────────
// Jado Lite — Customer App
// Promotion detail — read-only. Shows offer details and
// promoted products. No admin actions.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/routes/app_router.dart';
import '../../data/datasources/promotion_mock_datasource.dart';
import '../../domain/entities/promotion_entity.dart';
import '../../domain/value_objects/promotion_status.dart';
import '../bloc/promotion_bloc.dart';
import '../bloc/promotion_state.dart';
import '../widgets/promotion_status_badge.dart';

class PromotionDetailPage extends StatelessWidget {
  const PromotionDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PromotionBloc, PromotionState>(
      listener: (context, state) {
        if (state is PromotionFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is PromotionLoading) {
          return Scaffold(
            appBar: AppBar(title: const Text('Promotion')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (state is PromotionDetailLoaded) {
          return _DetailView(item: state.item);
        }
        if (state is PromotionFailure) {
          return Scaffold(
            appBar: AppBar(title: const Text('Promotion')),
            body: Center(child: Text(state.message)),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Promotion')),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

// ── Detail view ─────────────────────────────────────────────

class _DetailView extends StatelessWidget {
  final PromotionEntity item;
  const _DetailView({required this.item});

  String _fmtDate(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${m[d.month - 1]} ${d.day}, ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = PromotionStatusX.fromString(item.status);
    final isWide = MediaQuery.of(context).size.width > 768;
    final daysLeft = item.endDate.difference(DateTime.now()).inDays;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        centerTitle: false,
        actions: [
          PromotionStatusBadge(status: status),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 48 : 16,
          vertical: 16,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Countdown banner ────────────────────────
                if (daysLeft >= 0 && daysLeft <= 7)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: daysLeft <= 2
                          ? Colors.red.withValues(alpha: 0.08)
                          : Colors.orange.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: daysLeft <= 2
                            ? Colors.red.withValues(alpha: 0.3)
                            : Colors.orange.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          color: daysLeft <= 2 ? Colors.red : Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          daysLeft == 0
                              ? 'This offer ends today!'
                              : 'Only $daysLeft days left on this offer!',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: daysLeft <= 2 ? Colors.red : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),

                // ── Overview ────────────────────────────────
                _SectionCard(
                  title: 'Offer Details',
                  icon: Icons.local_offer_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 32,
                        runSpacing: 12,
                        children: [
                          _InfoBlock(
                            label: 'Start Date',
                            value: _fmtDate(item.startDate),
                          ),
                          _InfoBlock(
                            label: 'End Date',
                            value: _fmtDate(item.endDate),
                          ),
                          _InfoBlock(
                            label: 'Duration',
                            value:
                                '${item.endDate.difference(item.startDate).inDays} days',
                          ),
                        ],
                      ),
                      if (item.description != null) ...[
                        const SizedBox(height: 14),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        Text(
                          item.description!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.6,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── Promoted products ───────────────────────
                _SectionCard(
                  title: 'Products in this Offer (${item.productIds.length})',
                  icon: Icons.medication_outlined,
                  child: Column(
                    children: item.productIds
                        .map((id) => _ProductRow(productId: id))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Order Now CTA ───────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.push(AppRouter.orderCreate),
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: const Text('Order Now'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Product row ─────────────────────────────────────────────

class _ProductRow extends StatelessWidget {
  final String productId;
  const _ProductRow({required this.productId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.medication_outlined,
              size: 16,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              PromotionMockDataSource.productName(productId),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section card ────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border(
                bottom: BorderSide(color: color.withValues(alpha: 0.2)),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }
}

// ── Info block ──────────────────────────────────────────────

class _InfoBlock extends StatelessWidget {
  final String label;
  final String? value;
  const _InfoBlock({required this.label, this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 3),
          Text(value ?? '—', style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
