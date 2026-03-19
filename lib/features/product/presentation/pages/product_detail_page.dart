// product_detail_page.dart
// ─────────────────────────────────────────────────────────────
// Jado Lite — Customer App
// Product detail — read-only. Shows product info and allows
// customer to navigate to create an order.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/routes/app_router.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_state.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/value_objects/product_status.dart';
import '../widgets/product_image.dart';
import '../widgets/product_status_badge.dart';
import '../../../category/data/datasources/category_mock_datasource.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key});

  Future<String> _getCategoryName(String categoryId) async {
    try {
      final ds = CategoryMockDataSource();
      final cat = await ds.getById(categoryId);
      return cat.name;
    } catch (_) {
      return categoryId;
    }
  }

  String _formatPrice(double price) {
    final formatted = price.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (int i = 0; i < formatted.length; i++) {
      if (i > 0 && (formatted.length - i) % 3 == 0) buffer.write(',');
      buffer.write(formatted[i]);
    }
    return 'TZS $buffer';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProductLoading || state is ProductInitial) {
            return Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          if (state is ProductFailure) {
            return Scaffold(
              appBar: AppBar(),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: scheme.error),
                    const SizedBox(height: 16),
                    Text(state.message),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Go Back'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is ProductDetailLoaded) {
            return _buildDetail(context, state.item);
          }
          return Scaffold(appBar: AppBar());
        },
      ),
    );
  }

  Widget _buildDetail(BuildContext context, ProductEntity item) {
    final scheme = Theme.of(context).colorScheme;
    final statusEnum = ProductStatusX.fromString(item.status);
    final isAvailable = item.isAvailable &&
        (statusEnum == ProductStatus.active ||
            statusEnum == ProductStatus.featured);

    return CustomScrollView(
      slivers: [
        // ── Collapsing Image AppBar ─────────────────────────
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          // No edit/delete actions for customer
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                ProductImage(
                  imageUrl: item.imageUrl,
                  borderRadius: 0,
                  fit: BoxFit.cover,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black54],
                    ),
                  ),
                ),
                // Tags
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Row(
                    children: [
                      ProductStatusBadge(status: statusEnum),
                      const SizedBox(width: 8),
                      if (item.isNew) _overlayTag('NEW', Colors.blue),
                      if (item.isFeatured) ...[
                        const SizedBox(width: 6),
                        _overlayTag('FEATURED', Colors.amber.shade800),
                      ],
                      if (!item.isAvailable) ...[
                        const SizedBox(width: 6),
                        _overlayTag('UNAVAILABLE', Colors.red),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Body ───────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Name + Price ──
                Text(
                  item.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  _formatPrice(item.price),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 16),

                // ── Description ──
                if (item.description != null &&
                    item.description!.isNotEmpty) ...[
                  Text(
                    item.description!,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: 20),
                ],

                // ── Order Now button ──
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: isAvailable
                        ? () => context.push(AppRouter.orderCreate)
                        : null,
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: Text(
                      isAvailable ? 'Order Now' : 'Currently Unavailable',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Details Card ──
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Product Information',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Divider(height: 24),
                        FutureBuilder<String>(
                          future: _getCategoryName(item.categoryId),
                          builder: (_, snap) =>
                              _field(context, 'Category', snap.data ?? '...'),
                        ),
                        _field(context, 'Price', _formatPrice(item.price)),
                        _field(
                          context,
                          'Available',
                          item.isAvailable ? 'Yes' : 'No',
                        ),
                        _field(
                          context,
                          'Featured',
                          item.isFeatured ? 'Yes' : 'No',
                        ),
                        _field(
                          context,
                          'New Product',
                          item.isNew ? 'Yes' : 'No',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _overlayTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _field(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color:
                        Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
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