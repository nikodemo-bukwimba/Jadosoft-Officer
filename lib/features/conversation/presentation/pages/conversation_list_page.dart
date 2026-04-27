// lib/features/conversation/presentation/pages/conversation_list_page.dart
//
// Officer App — Conversations inbox.
// Officers CAN start conversations (with customers, admins, other officers).
// FAB added. currentUserId passed correctly to ConversationTile.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/routes/app_router.dart';
import '../../domain/entities/conversation_entity.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/conversation_event.dart';
import '../bloc/conversation_state.dart';
import '../widgets/conversation_tile.dart';

class ConversationListPage extends StatefulWidget {
  /// The actor_id of the currently authenticated officer.
  final String currentUserId;

  const ConversationListPage({super.key, required this.currentUserId});

  @override
  State<ConversationListPage> createState() => _ConversationListPageState();
}

class _ConversationListPageState extends State<ConversationListPage>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  List<ConversationEntity> _filtered(List<ConversationEntity> list) {
    if (_searchQuery.isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list.where((c) {
      final name = c.displayName(widget.currentUserId).toLowerCase();
      final pNames = c.participants.map((p) => p.name.toLowerCase()).join(' ');
      return name.contains(q) ||
          c.id.toLowerCase().contains(q) ||
          pNames.contains(q);
    }).toList();
  }

  List<ConversationEntity> _byTab(
    List<ConversationEntity> all,
    int tab,
  ) {
    switch (tab) {
      case 1:
        return all.where((c) => c.type == ConversationType.direct).toList();
      case 2:
        return all.where((c) => c.type == ConversationType.group).toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // ── Search bar ────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search conversations…',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    isDense: true,
                    filled: true,
                    fillColor:
                        cs.surfaceContainerHighest.withValues(alpha: 0.5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),
              // ── Tab bar ───────────────────────────────────────
              TabBar(
                controller: _tabController,
                onTap: (_) => setState(() {}),
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Direct'),
                  Tab(text: 'Groups'),
                ],
              ),
            ],
          ),
        ),
      ),
      // ── FAB: Officers CAN start conversations ──────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          AppRouter.conversationNewPath,
          extra: widget.currentUserId,
        ),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('New'),
        tooltip: 'Start a new conversation',
      ),
      body: BlocConsumer<ConversationBloc, ConversationState>(
        listener: (context, state) {
          if (state is ConversationFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: cs.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ConversationLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ConversationFailure) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 48, color: cs.error),
                  const SizedBox(height: 12),
                  Text(state.message),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context
                        .read<ConversationBloc>()
                        .add(ConversationLoadAllRequested()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          List<ConversationEntity> all = [];
          if (state is ConversationListLoaded) all = state.items;
          if (state is ConversationEmpty && _searchQuery.isEmpty) {
            return _empty(context);
          }

          final tabFiltered = _byTab(all, _tabController.index);
          final filtered = _filtered(tabFiltered);

          if (filtered.isEmpty) return _empty(context);

          return RefreshIndicator(
            onRefresh: () async => context
                .read<ConversationBloc>()
                .add(ConversationLoadAllRequested()),
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 88), // clear FAB
              itemCount: filtered.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: cs.outlineVariant),
              itemBuilder: (_, i) => ConversationTile(
                conversation: filtered[i],
                // ── KEY FIX: pass the officer's actor_id so
                // displayName() resolves "the other person" correctly.
                currentUserId: widget.currentUserId,
                onTap: () => context.push(
                  AppRouter.conversationDetailPath(filtered[i].id),
                  extra: widget.currentUserId,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            'No conversations yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap the New button to start a conversation.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => context.push(
              AppRouter.conversationNewPath,
              extra: widget.currentUserId,
            ),
            icon: const Icon(Icons.add),
            label: const Text('Start Conversation'),
          ),
        ],
      ),
    );
  }
}
