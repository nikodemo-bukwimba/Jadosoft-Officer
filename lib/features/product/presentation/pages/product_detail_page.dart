// product_detail_page.dart — Jado Lite Customer App
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jadosoft_officer/app/routes/app_router.dart';
import 'package:jadosoft_officer/features/cart/cart_cubit.dart';
import 'package:jadosoft_officer/features/cart/cart_item.dart';
import 'package:jadosoft_officer/features/product/presentation/bloc/product_bloc.dart';
import 'package:jadosoft_officer/features/product/presentation/bloc/product_state.dart';
import 'package:jadosoft_officer/features/product/domain/entities/product_entity.dart';
import 'package:jadosoft_officer/features/product/domain/value_objects/product_status.dart';
import 'package:jadosoft_officer/features/product/presentation/widgets/product_image.dart';
import 'package:jadosoft_officer/features/product/presentation/widgets/product_status_badge.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key});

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
    final hasVariant =
        item.defaultVariantId != null && item.defaultVariantId!.isNotEmpty;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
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
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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

                // // ── Add to Cart button ──
                // SizedBox(
                //   width: double.infinity,
                //   child: FilledButton.icon(
                //     onPressed: isAvailable && hasVariant
                //         ? () => _showAddToCartDialog(context, item)
                //         : null,
                //     icon: const Icon(Icons.add_shopping_cart_outlined),
                //     label: Text(
                //       isAvailable ? 'Add to Cart' : 'Currently Unavailable',
                //     ),
                //     style: FilledButton.styleFrom(
                //       padding: const EdgeInsets.symmetric(vertical: 14),
                //     ),
                //   ),
                // ),

                // const SizedBox(height: 8),

                // // ── View Cart button ──
                // BlocBuilder<CartCubit, CartState>(
                //   builder: (context, cartState) {
                //     if (cartState.isEmpty) return const SizedBox.shrink();
                //     return SizedBox(
                //       width: double.infinity,
                //       child: OutlinedButton.icon(
                //         onPressed: () => context.push(AppRouter.cart),
                //         icon: Badge(
                //           label: Text('${cartState.itemCount}'),
                //           child: const Icon(Icons.shopping_cart_outlined),
                //         ),
                //         label: Text(
                //           'View Cart — TZS ${cartState.total.toStringAsFixed(0)}',
                //         ),
                //         style: OutlinedButton.styleFrom(
                //           padding: const EdgeInsets.symmetric(vertical: 14),
                //         ),
                //       ),
                //     );
                //   },
                // ),

                const SizedBox(height: 16),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Product Information',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const Divider(height: 24),
                        _field(context, 'Category', item.categoryId),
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

  Future<void> _showAddToCartDialog(
    BuildContext context,
    ProductEntity item,
  ) async {
    int quantity = 1;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(item.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_formatPrice(item.price)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filled(
                    icon: const Icon(Icons.remove),
                    onPressed:
                        quantity > 1 ? () => setState(() => quantity--) : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '$quantity',
                      style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  IconButton.filled(
                    icon: const Icon(Icons.add),
                    onPressed: () => setState(() => quantity++),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Subtotal: ${_formatPrice(item.price * quantity)}',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      color: Theme.of(ctx).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.add_shopping_cart, size: 18),
              label: const Text('Add to Cart'),
              onPressed: () => Navigator.pop(dialogContext, true),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<CartCubit>().addItem(
            CartItem(
              variantId: item.defaultVariantId!,
              productId: item.id,
              productName: item.name,
              imageUrl: item.imageUrl,
              unitPrice: item.price,
              currency: 'TZS',
              quantity: quantity,
            ),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.name} added to cart'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'View Cart',
              onPressed: () => context.push(AppRouter.cart),
            ),
          ),
        );
      }
    }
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
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
