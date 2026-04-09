  import '../../../../core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/product_catalog_bloc.dart';
import '../bloc/product_catalog_event.dart';
import '../bloc/product_catalog_state.dart';
import '../widgets/product_catalog_card.dart';

class ProductCatalogListPage extends StatefulWidget {
  const ProductCatalogListPage({super.key});

  @override
  State<ProductCatalogListPage> createState() => _ProductCatalogListPageState();
}

class _ProductCatalogListPageState extends State<ProductCatalogListPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProductCatalogBloc>().add(ProductCatalogLoadAllRequested());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Productss')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .pushNamed('/product_catalogs/create')
            .then((_) => context.read<ProductCatalogBloc>().add(ProductCatalogLoadAllRequested())),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<ProductCatalogBloc, ProductCatalogState>(
        listener: (context, state) {
          if (state is ProductCatalogOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<ProductCatalogBloc>().add(ProductCatalogLoadAllRequested());
          }
          if (state is ProductCatalogFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProductCatalogLoading || state is ProductCatalogInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ProductCatalogEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: scheme.outlineVariant),
                  const SizedBox(height: 16),
                  Text(
                    'No products available.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is ProductCatalogFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.read<ProductCatalogBloc>().add(ProductCatalogLoadAllRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is ProductCatalogListLoaded) {
            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<ProductCatalogBloc>().add(ProductCatalogLoadAllRequested()),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.items.length,
                itemBuilder: (_, i) => ProductCatalogCard(
                  item: state.items[i],
                  onTap: () => Navigator.of(context)
                      .pushNamed('/product_catalogs/detail', arguments: {'id': state.items[i].id})
                      .then((_) => context.read<ProductCatalogBloc>().add(ProductCatalogLoadAllRequested())),
                  onDelete: () => context.read<ProductCatalogBloc>()
                      .add(ProductCatalogDeleteRequested(state.items[i].id)),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
