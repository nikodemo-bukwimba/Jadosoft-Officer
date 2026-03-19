// product_list_page.dart
// ─────────────────────────────────────────────────────────────
// Jado Lite — Customer App
// Product catalogue — browse only. No create/edit/delete.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/routes/app_router.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/view_mode_toggle.dart';
import '../widgets/product_grid_tile.dart';
import '../widgets/product_list_row.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  ProductViewMode _viewMode = ProductViewMode.grid;
  String _search = '';
  String? _filterStatus; // null = all, 'featured', 'new'

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(ProductLoadAllRequested());
  }

  void _navigateToDetail(String id) =>
      context.push(AppRouter.productDetailPath(id));

  String _formatPrice(double price) {
    final formatted = price.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (int i = 0; i < formatted.length; i++) {
      if (i > 0 && (formatted.length - i) % 3 == 0) buffer.write(',');
      buffer.write(formatted[i]);
    }
    return 'TZS $buffer';
  }

  List<ProductEntity> _applyFilters(List<ProductEntity> items) {
    var filtered = items.where((p) => p.isAvailable).toList();
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      filtered = filtered
          .where(
            (p) =>
                p.name.toLowerCase().contains(q) ||
                (p.description?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    }
    if (_filterStatus == 'featured') {
      filtered = filtered.where((p) => p.isFeatured).toList();
    } else if (_filterStatus == 'new') {
      filtered = filtered.where((p) => p.isNew).toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          ViewModeToggle(
            current: _viewMode,
            onChanged: (mode) => setState(() => _viewMode = mode),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // No FAB — customers don't create products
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
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ProductEmpty) {
            return _buildEmpty(context, scheme);
          }
          if (state is ProductFailure) {
            return _buildError(context, scheme, state.message);
          }
          if (state is ProductListLoaded) {
            final filtered = _applyFilters(state.items);
            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<ProductBloc>().add(ProductLoadAllRequested()),
              child: Column(
                children: [
                  _buildSearchBar(scheme),
                  _buildFilterChips(scheme),
                  Expanded(child: _buildView(filtered)),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  // ── Search bar ─────────────────────────────────────────────

  Widget _buildSearchBar(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search products…',
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: scheme.surfaceContainerLow,
        ),
        onChanged: (v) => setState(() => _search = v),
      ),
    );
  }

  // ── Filter chips ───────────────────────────────────────────

  Widget _buildFilterChips(ColorScheme scheme) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          _chip('All', null, scheme),
          const SizedBox(width: 8),
          _chip('Featured', 'featured', scheme),
          const SizedBox(width: 8),
          _chip('New', 'new', scheme),
        ],
      ),
    );
  }

  Widget _chip(String label, String? value, ColorScheme scheme) {
    final selected = _filterStatus == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filterStatus = value),
    );
  }

  // ── View router ────────────────────────────────────────────

  Widget _buildView(List<ProductEntity> items) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No products match your search.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    return switch (_viewMode) {
      ProductViewMode.grid => _buildGridView(items),
      ProductViewMode.cards => _buildGridView(items),
      ProductViewMode.list => _buildListView(items),
      ProductViewMode.details => _buildListView(items),
    };
  }

  // ── Grid view ──────────────────────────────────────────────

  Widget _buildGridView(List<ProductEntity> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 260,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => ProductGridTile(
        item: items[i],
        formatPrice: _formatPrice,
        onTap: () => _navigateToDetail(items[i].id),
      ),
    );
  }

  // ── List view ──────────────────────────────────────────────

  Widget _buildListView(List<ProductEntity> items) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: items.length,
      itemBuilder: (_, i) => ProductListRow(
        item: items[i],
        formatPrice: _formatPrice,
        onTap: () => _navigateToDetail(items[i].id),
        onDelete: () {}, // no-op — customer cannot delete
      ),
    );
  }

  // ── Empty / Error ──────────────────────────────────────────

  Widget _buildEmpty(BuildContext context, ColorScheme scheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.medication_outlined,
            size: 64,
            color: scheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No products available.',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            'Check back soon for new products.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, ColorScheme scheme, String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: scheme.error),
          const SizedBox(height: 16),
          Text(msg, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () =>
                context.read<ProductBloc>().add(ProductLoadAllRequested()),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
