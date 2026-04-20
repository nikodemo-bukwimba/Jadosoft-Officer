import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/routes/app_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/visit_entity.dart';
import '../../domain/value_objects/visit_status.dart';
import '../bloc/visit_bloc.dart';
import '../bloc/visit_event.dart';
import '../bloc/visit_state.dart';
import '../../../../core/utils/map_launcher.dart';

class VisitListPage extends StatefulWidget {
  const VisitListPage({super.key});

  @override
  State<VisitListPage> createState() => _VisitListPageState();
}

class _VisitListPageState extends State<VisitListPage> {
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _load();
    // Poll every 30s to pick up admin review/flag actions
    _pollTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) {
        if (mounted) _load();
      },
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _load() {
    final auth = context.read<AuthBloc>().state;
    final actorId =
        auth is AuthAuthenticated ? auth.activeSession.user.actorId : null;
    context
        .read<VisitBloc>()
        .add(VisitLoadAllRequested(officerActorId: actorId));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Visits')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRouter.visitCreate),
        icon: const Icon(Icons.login),
        label: const Text('Check In'),
      ),
      body: BlocConsumer<VisitBloc, VisitState>(
        listener: (c, s) {
          if (s is VisitOperationSuccess) {
            ScaffoldMessenger.of(c)
                .showSnackBar(SnackBar(content: Text(s.message)));
            _load();
          }
          if (s is VisitFailure) {
            ScaffoldMessenger.of(c).showSnackBar(
              SnackBar(content: Text(s.message), backgroundColor: scheme.error),
            );
          }
        },
        builder: (c, s) {
          if (s is VisitLoading || s is VisitInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s is VisitEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off_outlined,
                      size: 64, color: scheme.outlineVariant),
                  const SizedBox(height: 16),
                  Text('No visits yet.',
                      style: Theme.of(c)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Text('Tap Check In to start a visit.',
                      style: Theme.of(c).textTheme.bodyMedium?.copyWith(
                          color:
                              scheme.onSurfaceVariant.withValues(alpha: 0.7))),
                ],
              ),
            );
          }
          if (s is VisitFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: scheme.error),
                  const SizedBox(height: 16),
                  Text(s.message),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (s is VisitListLoaded) {
            return RefreshIndicator(
              onRefresh: () async => _load(),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: s.items.length,
                itemBuilder: (_, i) => _VisitCard(
                  item: s.items[i],
                  onTap: () =>
                      context.push(AppRouter.visitDetailPath(s.items[i].id)),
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

class _VisitCard extends StatelessWidget {
  final VisitEntity item;
  final VoidCallback onTap;

  const _VisitCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final st = VisitStatusX.fromString(item.status);
    final adminSt = VisitAdminStatusX.fromString(item.adminStatus);
    final hasGps =
        item.checkInLatitude != null && item.checkInLongitude != null;
    final name = item.customerName ?? 'Unknown Customer';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: st.color.withValues(alpha: 0.15),
                    child: Icon(st.icon, color: st.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.visitType.replaceAll('_', ' '),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  // Visit status badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: st.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: st.color.withValues(alpha: 0.4)),
                    ),
                    child: Text(st.displayName,
                        style: TextStyle(
                            color: st.color,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),

              // ── Admin status banner ─────────────────────────────
              if (adminSt != VisitAdminStatus.none) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: adminSt.color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: adminSt.color.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(adminSt.icon, size: 14, color: adminSt.color),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          adminSt == VisitAdminStatus.reviewed
                              ? item.adminNotes != null &&
                                      item.adminNotes!.isNotEmpty
                                  ? 'Reviewed: ${item.adminNotes}'
                                  : 'Reviewed by admin'
                              : item.flagReason != null &&
                                      item.flagReason!.isNotEmpty
                                  ? 'Flagged: ${item.flagReason}'
                                  : 'Flagged by admin',
                          style: TextStyle(
                              fontSize: 11,
                              color: adminSt.color,
                              fontWeight: FontWeight.w600),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (item.discussionSummary != null &&
                  item.discussionSummary!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  item.discussionSummary!,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.schedule,
                      size: 14, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    _formatDt(item.checkInAt),
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  if (item.durationMinutes != null) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.timer_outlined,
                        size: 14, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text('${item.durationMinutes} min',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                  if (hasGps) ...[
                    const SizedBox(width: 12),
                    Tooltip(
                      message: 'Open in Map',
                      child: InkWell(
                        onTap: () => MapLauncher.open(
                            lat: item.checkInLatitude!,
                            lng: item.checkInLongitude!,
                            label: name),
                        borderRadius: BorderRadius.circular(4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.gps_fixed,
                                size: 14, color: scheme.primary),
                            const SizedBox(width: 4),
                            Text('GPS',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                        color: scheme.primary,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                        decorationColor: scheme.primary)),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (item.photoUrls.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.photo_library_outlined,
                        size: 14, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text('${item.photoUrls.length}',
                        style: Theme.of(context).textTheme.labelSmall),
                  ],
                  if (item.products.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.medication_outlined,
                        size: 14, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text('${item.products.length}',
                        style: Theme.of(context).textTheme.labelSmall),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDt(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}  '
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}';
}
