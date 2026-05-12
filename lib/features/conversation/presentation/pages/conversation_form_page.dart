// lib/features/conversation/presentation/pages/conversation_form_page.dart
//
// Officer App — New Conversation / Broadcast form.
//
// HOW CONTACTS LOAD:
//   The officer app has NO OfficerBloc. Available contact sources are:
//     1. CustomerBloc  — all customers in the org branch
//     2. Existing conversations — participants from prior conversations
//        (this is how other officers/admins appear as contacts)
//   Both sources are merged in _rebuildContacts() and pre-seeded into
//   the ConversationBloc name cache via registerName().
//
// This matches exactly what the admin app does, just without ActorBloc
// since the officer app does not have that feature registered.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/routes/app_router.dart';
import '../../../customer/presentation/bloc/customer_bloc.dart';
import '../../../customer/presentation/bloc/customer_event.dart';
import '../../../customer/presentation/bloc/customer_state.dart';
import '../../domain/entities/conversation_entity.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/conversation_event.dart';
import '../bloc/conversation_state.dart';

enum ConversationFormMode { create, edit }

class ConversationFormPage extends StatefulWidget {
  final ConversationFormMode mode;
  final String? id;

  const ConversationFormPage({
    super.key,
    required this.mode,
    this.id,
  });

  @override
  State<ConversationFormPage> createState() => _ConversationFormPageState();
}

class _ConversationFormPageState extends State<ConversationFormPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final _broadcastMsgController = TextEditingController();
  final _contactSearchCtrl = TextEditingController();
  String _contactSearch = '';
  final _broadcastSearchCtrl = TextEditingController();
  String _broadcastSearch = '';

  String _type = 'direct';
  final Set<String> _selectedIds = {};
  final Set<String> _broadcastConvIds = {};
  final Set<String> _broadcastNewContactIds = {};

  // Merged contact list — rebuilt whenever CustomerBloc emits.
  List<Map<String, String>> _contacts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Load customers — the primary contact source in officer app.
    context.read<CustomerBloc>().add(CustomerLoadAllRequested());
    // Also load existing conversations so prior participants appear as contacts.
    context.read<ConversationBloc>().add(ConversationLoadAllRequested());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _messageController.dispose();
    _broadcastMsgController.dispose();
    _contactSearchCtrl.dispose();
    _broadcastSearchCtrl.dispose();
    super.dispose();
  }

  // ── _rebuildContacts ──────────────────────────────────────
  // Merges all available contact sources into one deduplicated list.
  // Called by BlocListener whenever CustomerBloc or ConversationBloc emits.

  void _rebuildContacts() {
    final convBloc = context.read<ConversationBloc>();
    final currentUserId = convBloc.currentUserId;
    final lowerSelf = currentUserId.toLowerCase();

    bool isSelf(String id) =>
        id.isEmpty || id == currentUserId || id.toLowerCase() == lowerSelf;

    final seen = <String>{};
    final contacts = <Map<String, String>>[];

    // ── Source 1: Customers ────────────────────────────────
    // c.id is the actor_id for customers in the officer app.
    final customerState = context.read<CustomerBloc>().state;
    if (customerState is CustomerListLoaded) {
      for (final c in customerState.items) {
        if (isSelf(c.id) || seen.contains(c.id)) continue;
        seen.add(c.id);
        // Pre-seed name cache so conversation detail resolves names.
        convBloc.registerName(c.id, c.name);
        contacts.add({
          'id': c.id,
          'name': c.name,
          'role': 'customer',
        });
      }
    }

    // ── Source 2: Participants from existing conversations ─
    // This is how officers/admins/managers appear as contacts —
    // anyone the current user has already conversed with.
    final convState = context.read<ConversationBloc>().state;
    if (convState is ConversationListLoaded) {
      for (final conv in convState.items) {
        for (final p in conv.participants) {
          if (isSelf(p.id) || seen.contains(p.id)) continue;
          seen.add(p.id);
          convBloc.registerName(p.id, p.name);
          contacts.add({
            'id': p.id,
            'name': p.name,
            'role': p.role,
          });
        }
      }
    }

    setState(() => _contacts = contacts);
  }

  // ── Role display helpers ──────────────────────────────────

  String _displayRole(String role) {
    return switch (role.toLowerCase()) {
      'customer' => 'Customer',
      'officer' => 'Officer',
      'manager' || 'org_admin' || 'admin' || 'owner' => 'Manager',
      _ => role,
    };
  }

  Color _roleColor(String role) {
    return switch (role.toLowerCase()) {
      'customer' => Colors.orange,
      'officer' => Colors.teal,
      'manager' || 'org_admin' || 'admin' || 'owner' => Colors.indigo,
      _ => Colors.grey,
    };
  }

  IconData _roleIcon(String role) {
    return switch (role.toLowerCase()) {
      'customer' => Icons.storefront,
      'officer' => Icons.badge,
      'manager' ||
      'org_admin' ||
      'admin' ||
      'owner' =>
        Icons.admin_panel_settings,
      _ => Icons.person,
    };
  }

  // ── Submit helpers ────────────────────────────────────────

  bool get _canSubmit {
    if (_selectedIds.isEmpty) return false;
    if (_type == 'direct' && _selectedIds.length != 1) return false;
    if (_type == 'group' && _selectedIds.length < 2) return false;
    if (_type == 'group' && _titleController.text.trim().isEmpty) return false;
    return true;
  }

  void _submit() {
    if (!_canSubmit) return;
    context.read<ConversationBloc>().add(
          ConversationStartNewRequested(
            type: _type,
            title: _type == 'group' ? _titleController.text.trim() : null,
            participants:
                _contacts.where((c) => _selectedIds.contains(c['id'])).toList(),
            firstMessage: _messageController.text.trim().isNotEmpty
                ? _messageController.text.trim()
                : null,
          ),
        );
  }

  void _submitBroadcast() {
    final msg = _broadcastMsgController.text.trim();
    if (msg.isEmpty) return;
    if (_broadcastConvIds.isEmpty && _broadcastNewContactIds.isEmpty) return;
    final bloc = context.read<ConversationBloc>();
    if (_broadcastConvIds.isNotEmpty) {
      bloc.add(ConversationBroadcastRequested(
        conversationIds: _broadcastConvIds.toList(),
        content: msg,
      ));
    }
    for (final contactId in _broadcastNewContactIds) {
      final contact = _contacts.firstWhere((c) => c['id'] == contactId);
      bloc.add(ConversationStartNewRequested(
        type: 'direct',
        participants: [contact],
        firstMessage: msg,
      ));
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        'Broadcasting to ${_broadcastConvIds.length + _broadcastNewContactIds.length} recipients...',
      ),
    ));
    context.go('/conversations');
  }

  void _toggle(String id) {
    setState(() {
      if (_type == 'direct') {
        if (_selectedIds.contains(id)) {
          _selectedIds.remove(id);
        } else {
          _selectedIds
            ..clear()
            ..add(id);
        }
      } else {
        if (_selectedIds.contains(id)) {
          _selectedIds.remove(id);
        } else if (_selectedIds.length < 10) {
          _selectedIds.add(id);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Max 10 participants')),
          );
        }
      }
    });
  }

  // ── Build ─────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;

    return MultiBlocListener(
      listeners: [
        // Rebuild contacts whenever customer list arrives
        BlocListener<CustomerBloc, CustomerState>(
          listener: (_, __) => _rebuildContacts(),
        ),
        // Rebuild contacts when conversation list loads
        // (picks up prior participants — officers, managers, etc.)
        BlocListener<ConversationBloc, ConversationState>(
          listener: (ctx, state) {
            if (state is ConversationListLoaded || state is ConversationEmpty) {
              _rebuildContacts();
            }
            if (state is ConversationNewCreated) {
              ctx.go(
                AppRouter.conversationDetailPath(state.conversationId),
              );
            }
            if (state is ConversationFailure) {
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
            if (state is ConversationBroadcastSuccess) {
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                content: Text(
                  'Sent to ${state.sentCount} conversations',
                ),
              ));
              ctx.go('/conversations');
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('New'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/conversations'),
          ),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Conversation'),
              Tab(text: 'Broadcast'),
            ],
          ),
        ),
        body: BlocBuilder<ConversationBloc, ConversationState>(
          builder: (ctx, state) {
            if (state is ConversationLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              controller: _tabController,
              children: [
                _buildNewConversationTab(context, isWide),
                _buildBroadcastTab(context, isWide),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── New Conversation tab ──────────────────────────────────

  Widget _buildNewConversationTab(BuildContext context, bool isWide) {
    final cs = Theme.of(context).colorScheme;

    // Group contacts by normalised role
    final customers = _contacts.where((c) => c['role'] == 'customer').toList();
    final officers = _contacts.where((c) => c['role'] == 'officer').toList();
    final managers = _contacts
        .where((c) =>
            c['role'] == 'manager' ||
            c['role'] == 'org_admin' ||
            c['role'] == 'admin' ||
            c['role'] == 'owner')
        .toList();
    final others = _contacts
        .where((c) =>
            c['role'] != 'customer' &&
            c['role'] != 'officer' &&
            c['role'] != 'manager' &&
            c['role'] != 'org_admin' &&
            c['role'] != 'admin' &&
            c['role'] != 'owner')
        .toList();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Type selector ─────────────────────────────
              Text(
                'Type',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _TypeCard(
                      icon: Icons.person,
                      label: 'Direct',
                      subtitle: '1-on-1',
                      selected: _type == 'direct',
                      onTap: () => setState(() {
                        _type = 'direct';
                        if (_selectedIds.length > 1) _selectedIds.clear();
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeCard(
                      icon: Icons.group,
                      label: 'Group',
                      subtitle: 'Up to 10',
                      selected: _type == 'group',
                      onTap: () => setState(() => _type = 'group'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Group name ────────────────────────────────
              if (_type == 'group') ...[
                Text(
                  'Group Name',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'Enter group name...',
                    prefixIcon: const Icon(Icons.group),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 24),
              ],

              // ── Contact header ────────────────────────────
              Row(
                children: [
                  Text(
                    _type == 'direct'
                        ? 'Select Contact'
                        : 'Select Participants',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  if (_type == 'group')
                    Text(
                      '${_selectedIds.length}/10',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: cs.outline),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // ── Search ────────────────────────────────────
              _ContactSearchField(
                controller: _contactSearchCtrl,
                onChanged: (v) => setState(() => _contactSearch = v),
              ),
              const SizedBox(height: 8),

              // ── Contact list ──────────────────────────────
              if (_contacts.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.people_outline, size: 48, color: cs.outline),
                        const SizedBox(height: 12),
                        Text(
                          'Loading contacts...',
                          style: TextStyle(color: cs.outline),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your customers will appear here.\n'
                          'Officers and managers appear once you\n'
                          'have exchanged messages with them.',
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                if (managers.isNotEmpty) ...[
                  _SectionHeader(
                    label: 'Managers & Admins',
                    icon: Icons.admin_panel_settings,
                    color: Colors.indigo,
                  ),
                  const SizedBox(height: 4),
                  ..._filteredTiles(
                    managers,
                    _selectedIds,
                    (id) => _toggle(id),
                  ),
                  const SizedBox(height: 12),
                ],
                if (officers.isNotEmpty) ...[
                  _SectionHeader(
                    label: 'Officers',
                    icon: Icons.badge,
                    color: Colors.teal,
                  ),
                  const SizedBox(height: 4),
                  ..._filteredTiles(
                    officers,
                    _selectedIds,
                    (id) => _toggle(id),
                  ),
                  const SizedBox(height: 12),
                ],
                if (customers.isNotEmpty) ...[
                  _SectionHeader(
                    label: 'Customers',
                    icon: Icons.storefront,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 4),
                  ..._filteredTiles(
                    customers,
                    _selectedIds,
                    (id) => _toggle(id),
                  ),
                  if (others.isNotEmpty) const SizedBox(height: 12),
                ],
                if (others.isNotEmpty) ...[
                  _SectionHeader(
                    label: 'Others',
                    icon: Icons.person,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 4),
                  ..._filteredTiles(
                    others,
                    _selectedIds,
                    (id) => _toggle(id),
                  ),
                ],
              ],

              // ── First message ─────────────────────────────
              const SizedBox(height: 24),
              Text(
                'First Message (Optional)',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _messageController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Type your first message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _canSubmit ? _submit : null,
                  icon: const Icon(Icons.send),
                  label: Text(
                    _type == 'direct' ? 'Start Conversation' : 'Create Group',
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Broadcast tab ─────────────────────────────────────────

  Widget _buildBroadcastTab(BuildContext context, bool isWide) {
    final cs = Theme.of(context).colorScheme;
    final convBloc = context.read<ConversationBloc>();
    final currentUserId = convBloc.currentUserId;
    final convState = convBloc.state;

    final List<ConversationEntity> existingConvs = convState
            is ConversationListLoaded
        ? convState.items.where((c) => c.hasParticipant(currentUserId)).toList()
        : [];

    final existingParticipantIds = existingConvs
        .where((c) => c.type == ConversationType.direct)
        .expand((c) =>
            c.participants.where((p) => p.id != currentUserId).map((p) => p.id))
        .toSet();

    final newContacts = _contacts
        .where((c) => !existingParticipantIds.contains(c['id']))
        .toList();

    final totalSelected =
        _broadcastConvIds.length + _broadcastNewContactIds.length;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Broadcast Message',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _broadcastMsgController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Type the message to broadcast...',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 48),
                    child: Icon(Icons.campaign),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              Text(
                'Existing Conversations',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'Send to conversations you already have',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: cs.outline),
              ),
              const SizedBox(height: 8),
              _ContactSearchField(
                controller: _broadcastSearchCtrl,
                hint: 'Search conversations or contacts...',
                onChanged: (v) => setState(() => _broadcastSearch = v),
              ),
              const SizedBox(height: 8),
              ...existingConvs
                  .where((c) =>
                      _broadcastSearch.isEmpty ||
                      c
                          .displayName(currentUserId)
                          .toLowerCase()
                          .contains(_broadcastSearch.toLowerCase()))
                  .map((c) {
                final name = c.displayName(currentUserId);
                final selected = _broadcastConvIds.contains(c.id);
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: selected
                          ? cs.primary
                          : cs.outlineVariant.withValues(alpha: 0.3),
                      width: selected ? 1.5 : 0.5,
                    ),
                  ),
                  color: selected
                      ? cs.primaryContainer.withValues(alpha: 0.15)
                      : null,
                  child: ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    leading: CircleAvatar(
                      radius: 18,
                      backgroundColor: cs.primaryContainer,
                      child: c.type == ConversationType.group
                          ? Icon(Icons.group, size: 16, color: cs.primary)
                          : Text(
                              name.isNotEmpty ? name[0].toUpperCase() : '?',
                              style: TextStyle(
                                color: cs.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                    title: Text(
                      name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    subtitle: Text(
                      c.type == ConversationType.group
                          ? 'Group • ${c.participants.length} members'
                          : 'Direct',
                      style: TextStyle(fontSize: 10, color: cs.outline),
                    ),
                    trailing: selected
                        ? Icon(Icons.check_circle, color: cs.primary)
                        : Icon(Icons.circle_outlined,
                            color: cs.outlineVariant, size: 20),
                    onTap: () => setState(() {
                      if (selected) {
                        _broadcastConvIds.remove(c.id);
                      } else {
                        _broadcastConvIds.add(c.id);
                      }
                    }),
                  ),
                );
              }),
              if (newContacts.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'New Recipients',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'A new conversation will be created for each',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: cs.outline),
                ),
                const SizedBox(height: 8),
                ..._filteredTiles(
                  newContacts,
                  _broadcastNewContactIds,
                  (id) => setState(() {
                    if (_broadcastNewContactIds.contains(id)) {
                      _broadcastNewContactIds.remove(id);
                    } else {
                      _broadcastNewContactIds.add(id);
                    }
                  }),
                  query: _broadcastSearch,
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: totalSelected > 0 &&
                          _broadcastMsgController.text.trim().isNotEmpty
                      ? _submitBroadcast
                      : null,
                  icon: const Icon(Icons.campaign),
                  label: Text(
                    'Broadcast to $totalSelected'
                    ' recipient${totalSelected == 1 ? '' : 's'}',
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────

  List<Widget> _filteredTiles(
    List<Map<String, String>> contacts,
    Set<String> selected,
    void Function(String id) onTap, {
    String? query,
  }) {
    final q = (query ?? _contactSearch).toLowerCase();
    return contacts
        .where((c) =>
            q.isEmpty ||
            (c['name'] ?? '').toLowerCase().contains(q) ||
            (c['id'] ?? '').toLowerCase().contains(q))
        .map((c) {
      final isSelected = selected.contains(c['id']);
      final role = c['role'] ?? '';
      final color = _roleColor(role);
      final cs = Theme.of(context).colorScheme;
      return Card(
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected
                ? cs.primary
                : cs.outlineVariant.withValues(alpha: 0.3),
            width: isSelected ? 1.5 : 0.5,
          ),
        ),
        color: isSelected ? cs.primaryContainer.withValues(alpha: 0.15) : null,
        child: ListTile(
          onTap: () => onTap(c['id']!),
          dense: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.15),
            child: Text(
              (c['name'] ?? '?')[0].toUpperCase(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          title: Text(
            c['name'] ?? '',
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          subtitle: Text(
            _displayRole(role),
            style: TextStyle(
              fontSize: 11,
              color: color.withValues(alpha: 0.8),
            ),
          ),
          trailing: isSelected
              ? Icon(Icons.check_circle, color: cs.primary)
              : Icon(Icons.circle_outlined, color: cs.outlineVariant, size: 20),
        ),
      );
    }).toList();
  }
}

// ── Supporting widgets ────────────────────────────────────────

class _ContactSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final void Function(String) onChanged;

  const _ContactSearchField({
    required this.controller,
    this.hint = 'Search contacts...',
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          isDense: true,
        ),
        onChanged: onChanged,
      );
}

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? cs.primary : cs.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      color: selected ? cs.primaryContainer.withValues(alpha: 0.3) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon,
                  size: 32, color: selected ? cs.primary : cs.onSurfaceVariant),
              const SizedBox(height: 8),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selected ? cs.primary : cs.onSurface)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: cs.outline)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _SectionHeader({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 2),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    )),
          ],
        ),
      );
}
