import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/product_catalog_bloc.dart';
import '../bloc/product_catalog_event.dart';
import '../bloc/product_catalog_state.dart';

class ProductCatalogDetailPage extends StatelessWidget {
  const ProductCatalogDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: () {
              final state = context.read<ProductCatalogBloc>().state;
              if (state is ProductCatalogDetailLoaded) {
                Navigator.of(context).pushNamed(
                  '/product_catalogs/edit',
                  arguments: {'id': state.item.id},
                );
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<ProductCatalogBloc, ProductCatalogState>(
        builder: (context, state) {
          if (state is ProductCatalogLoading || state is ProductCatalogInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ProductCatalogFailure) {
            return Center(child: Text(state.message));
          }
          if (state is ProductCatalogDetailLoaded) {
            final item = state.item;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    _buildField(context, 'Name', item.name),
                    _buildField(context, 'Description', item.description?.toString() ?? ''),
                    _buildField(context, 'Sku', item.sku?.toString() ?? ''),
                    _buildField(context, 'Price', item.price.toStringAsFixed(2)),
                    _buildField(context, 'Category Name', item.categoryName?.toString() ?? ''),
                    _buildField(context, 'Is Available', item.isAvailable.toString()),
                    _buildField(context, 'Is Featured', item.isFeatured.toString()),
                    _buildField(context, 'Image Url', item.imageUrl?.toString() ?? ''),
                    _buildField(context, 'Created At', item.createdAt.toIso8601String().split('T').first),
                    ],
                  ),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildField(BuildContext context, String label, String value) {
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
