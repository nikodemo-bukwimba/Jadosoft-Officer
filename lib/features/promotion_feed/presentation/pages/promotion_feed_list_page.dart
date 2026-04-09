  import '../../../../core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/promotion_feed_bloc.dart';
import '../bloc/promotion_feed_event.dart';
import '../bloc/promotion_feed_state.dart';
import '../widgets/promotion_feed_card.dart';

class PromotionFeedListPage extends StatefulWidget {
  const PromotionFeedListPage({super.key});

  @override
  State<PromotionFeedListPage> createState() => _PromotionFeedListPageState();
}

class _PromotionFeedListPageState extends State<PromotionFeedListPage> {
  @override
  void initState() {
    super.initState();
    context.read<PromotionFeedBloc>().add(PromotionFeedLoadAllRequested());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Promotionss')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .pushNamed('/promotion_feeds/create')
            .then((_) => context.read<PromotionFeedBloc>().add(PromotionFeedLoadAllRequested())),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<PromotionFeedBloc, PromotionFeedState>(
        listener: (context, state) {
          if (state is PromotionFeedOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<PromotionFeedBloc>().add(PromotionFeedLoadAllRequested());
          }
          if (state is PromotionFeedFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is PromotionFeedLoading || state is PromotionFeedInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PromotionFeedEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: scheme.outlineVariant),
                  const SizedBox(height: 16),
                  Text(
                    'No active promotions.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is PromotionFeedFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.read<PromotionFeedBloc>().add(PromotionFeedLoadAllRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is PromotionFeedListLoaded) {
            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<PromotionFeedBloc>().add(PromotionFeedLoadAllRequested()),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.items.length,
                itemBuilder: (_, i) => PromotionFeedCard(
                  item: state.items[i],
                  onTap: () => Navigator.of(context)
                      .pushNamed('/promotion_feeds/detail', arguments: {'id': state.items[i].id})
                      .then((_) => context.read<PromotionFeedBloc>().add(PromotionFeedLoadAllRequested())),
                  onDelete: () => context.read<PromotionFeedBloc>()
                      .add(PromotionFeedDeleteRequested(state.items[i].id)),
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
