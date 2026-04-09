import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/promotion_feed_bloc.dart';
import '../bloc/promotion_feed_event.dart';
import '../bloc/promotion_feed_state.dart';

class PromotionFeedDetailPage extends StatelessWidget {
  const PromotionFeedDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Promotions Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: () {
              final state = context.read<PromotionFeedBloc>().state;
              if (state is PromotionFeedDetailLoaded) {
                Navigator.of(context).pushNamed(
                  '/promotion_feeds/edit',
                  arguments: {'id': state.item.id},
                );
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<PromotionFeedBloc, PromotionFeedState>(
        builder: (context, state) {
          if (state is PromotionFeedLoading || state is PromotionFeedInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PromotionFeedFailure) {
            return Center(child: Text(state.message));
          }
          if (state is PromotionFeedDetailLoaded) {
            final item = state.item;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    _buildField(context, 'Title', item.title),
                    _buildField(context, 'Body', item.body?.toString() ?? ''),
                    _buildField(context, 'Update Type', item.updateType?.toString() ?? ''),
                    _buildField(context, 'Target Segment', item.targetSegment?.toString() ?? ''),
                    _buildField(context, 'Send In App', item.sendInApp.toString()),
                    _buildField(context, 'Send Whatsapp', item.sendWhatsapp.toString()),
                    _buildField(context, 'Send Sms', item.sendSms.toString()),
                    _buildField(context, 'Status', item.status),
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
