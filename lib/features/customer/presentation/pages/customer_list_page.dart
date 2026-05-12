import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/routes/app_router.dart';
import '../../domain/entities/customer_entity.dart';
import '../bloc/customer_bloc.dart';
import '../bloc/customer_event.dart';
import '../bloc/customer_state.dart';
import '../widgets/customer_card_tile.dart';
import '../widgets/customer_list_row.dart';
import '../widgets/customer_table_row.dart';

enum _ViewMode { cards, list, details }

class CustomerListPage extends StatefulWidget {
  const CustomerListPage({super.key});

  @override
  State<CustomerListPage> createState() => _CustomerListPageState();
}

class _CustomerListPageState extends State<CustomerListPage> {
  _ViewMode _viewMode = _ViewMode.cards;

  @override
  void initState() {
    super.initState();
    context.read<CustomerBloc>().add(CustomerLoadAllRequested());
  }

  void _load() =>
      context.read<CustomerBloc>().add(CustomerLoadAllRequested());

  Future<void> _refresh() async {
    _load();
    await context
        .read<CustomerBloc>()
        .stream
        .firstWhere((s) => s is! CustomerLoading);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Customers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _load,
          ),
          _buildViewToggle(scheme),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRouter.customerCreate),
        child: const Icon(Icons.store_outlined),
      ),
      body: BlocConsumer<CustomerBloc, CustomerState>(
        listener: (context, state) {
          if (state is CustomerOperationSuccess) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
            _load();
          }
          if (state is CustomerFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CustomerLoading || state is CustomerInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is CustomerEmpty) return _buildEmpty(scheme);
          if (state is CustomerFailure) {
            return _buildError(scheme, state.message);
          }
          if (state is CustomerListLoaded) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: _buildView(state.items),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildViewToggle(ColorScheme scheme) {
    const modes = [
      (_ViewMode.cards, Icons.dashboard_outlined, 'Cards'),
      (_ViewMode.list, Icons.view_list_outlined, 'List'),
      (_ViewMode.details, Icons.table_rows_outlined, 'Details'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: modes.map((m) {
          final sel = m.$1 == _viewMode;
          return Tooltip(
            message: m.$3,
            child: GestureDetector(
              onTap: () => setState(() => _viewMode = m.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: sel ? scheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  m.$2,
                  size: 18,
                  color: sel ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildView(List<CustomerEntity> items) => switch (_viewMode) {
        _ViewMode.cards => _buildCardsView(items),
        _ViewMode.list => _buildListView(items),
        _ViewMode.details => _buildDetailsView(items),
      };

  Widget _buildCardsView(List<CustomerEntity> items) {
    final w = MediaQuery.of(context).size.width;
    if (w >= 1024) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: w >= 1200 ? 3 : 2,
          childAspectRatio: 2.2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 0,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => CustomerCardTile(
          item: items[i],
          onTap: () => context.push(AppRouter.customerDetailPath(items[i].id)),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) => CustomerCardTile(
        item: items[i],
        onTap: () => context.push(AppRouter.customerDetailPath(items[i].id)),
      ),
    );
  }

  Widget _buildListView(List<CustomerEntity> items) => ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: items.length,
        itemBuilder: (_, i) => CustomerListRow(
          item: items[i],
          onTap: () =>
              context.push(AppRouter.customerDetailPath(items[i].id)),
        ),
      );

  Widget _buildDetailsView(List<CustomerEntity> items) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 44),
                const SizedBox(width: 12),
                Expanded(
                    flex: 3,
                    child: Text('Name',
                        style: _headerStyle(scheme))),
                Expanded(
                    flex: 2,
                    child: Text('Type',
                        style: _headerStyle(scheme))),
                Expanded(
                    flex: 2,
                    child: Text('Phone',
                        style: _headerStyle(scheme))),
              ],
            ),
          ),
          ...items.asMap().entries.map(
                (e) => CustomerTableRow(
                  item: e.value,
                  isLast: e.key == items.length - 1,
                  onTap: () => context
                      .push(AppRouter.customerDetailPath(e.value.id)),
                ),
              ),
        ],
      ),
    );
  }

  TextStyle _headerStyle(ColorScheme scheme) => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: scheme.onSurfaceVariant,
      );

  Widget _buildEmpty(ColorScheme scheme) => RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.store_outlined,
                      size: 64, color: scheme.outlineVariant),
                  const SizedBox(height: 16),
                  Text(
                    'No customers yet.',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pull down to refresh or tap + to add one.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant
                              .withValues(alpha: 0.6),
                        ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildError(ColorScheme scheme, String message) =>
      RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 48, color: scheme.error),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(message, textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}