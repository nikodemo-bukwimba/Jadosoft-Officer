// === FILE: lib/features/visit/presentation/pages/visit_detail_page.dart ===
// Officer App version:
//   - Admin Actions section (Accept / Flag / Unflag) removed.
//   - Admin Comments section removed (officers don't write admin comments).
//   - Check-Out action added for in-progress visits (status = pending).
//   - Delete button removed.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/visit_entity.dart';
import '../../domain/value_objects/visit_status.dart';
import '../bloc/visit_bloc.dart';
import '../bloc/visit_event.dart';
import '../bloc/visit_state.dart';
import '../../../../core/utils/map_launcher.dart';

class VisitDetailPage extends StatelessWidget {
  final String visitId;

  const VisitDetailPage({
    super.key,
    required this.visitId,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Visit Detail')),
      body: BlocConsumer<VisitBloc, VisitState>(
        listener: (c, s) {
          if (s is VisitOperationSuccess) {
            ScaffoldMessenger.of(c)
                .showSnackBar(SnackBar(content: Text(s.message)));
            if (s.updatedItem != null) {
              c.read<VisitBloc>().add(VisitLoadOneRequested(s.updatedItem!.id));
            } else {
              c.pop();
            }
          }
          if (s is VisitFailure) {
            ScaffoldMessenger.of(c).showSnackBar(
              SnackBar(
                  content: Text(s.message), backgroundColor: scheme.error),
            );
          }
        },
        builder: (c, s) {
          if (s is VisitLoading || s is VisitInitial) {
            return const Center(child: CircularProgressIndicator());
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
                    onPressed: () => c.pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }
          if (s is VisitDetailLoaded) return _body(context, s.item);
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _body(BuildContext context, VisitEntity item) {
    final scheme = Theme.of(context).colorScheme;
    final st = VisitStatusX.fromString(item.status);
    final isWide = MediaQuery.of(context).size.width >= 600;
    final hasGps = item.gpsLat != null && item.gpsLng != null;
    final displayName =
        item.businessName ?? item.customerName ?? 'Unknown Business';

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? MediaQuery.of(context).size.width * 0.1 : 16,
        vertical: 16,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: st.color.withValues(alpha: 0.15),
                      child:
                          Icon(Icons.location_on, color: st.color, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          if (item.visitType != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              item.visitType!
                                  .replaceAll('_', ' ')
                                  .toUpperCase(),
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurfaceVariant,
                                  letterSpacing: 0.5),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: st.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: st.color.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              st.displayName,
                              style: TextStyle(
                                  color: st.color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Officer Action: Check-Out ───────────────────────────────
            // Shown only when visit is still in-progress (pending).
            if (st == VisitStatus.pending) ...[
              _checkOutCard(context, item),
              const SizedBox(height: 12),
            ],

            // ── Flag Reason (set by admin — read-only for officer) ─────
            if (item.flagReason != null && item.flagReason!.isNotEmpty) ...[
              Card(
                color: Colors.red.withValues(alpha: 0.06),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.flag, color: Colors.red, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Flagged by Admin',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                        color: Colors.red,
                                        fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(item.flagReason!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: Colors.red.shade700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // ── Discussion Summary ────────────────────────────────────
            if (item.discussionSummary != null &&
                item.discussionSummary!.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Discussion Summary',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700)),
                      const Divider(height: 20),
                      Text(item.discussionSummary!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(height: 1.5)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // ── Outcome ───────────────────────────────────────────────
            if (item.outcome != null || item.outcomeStatus != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Outcome',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700)),
                      const Divider(height: 20),
                      if (item.outcome != null)
                        _row(context, Icons.check_circle_outline, 'Result',
                            item.outcome!),
                      if (item.outcomeStatus != null)
                        _row(context, Icons.mood, 'Status',
                            item.outcomeStatus!.replaceAll('_', ' ')),
                      if (item.durationMinutes != null)
                        _row(context, Icons.timer_outlined, 'Duration',
                            '${item.durationMinutes} min'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // ── Visit Information ─────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Visit Information',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700)),
                    const Divider(height: 24),
                    _row(context, Icons.store, 'Customer', displayName),
                    _row(context, Icons.calendar_today, 'Visit Date',
                        item.visitDate.toIso8601String().split('T').first),
                    if (item.ownerPhone != null)
                      _row(context, Icons.phone, 'Owner Phone',
                          item.ownerPhone!),
                    if (item.businessPhone != null)
                      _row(context, Icons.phone_android, 'Business Phone',
                          item.businessPhone!),
                    if (hasGps)
                      _gpsRow(context, item)
                    else
                      _row(context, Icons.gps_not_fixed_outlined, 'GPS',
                          'Not recorded',
                          muted: true),
                    if (item.notes != null && item.notes!.isNotEmpty)
                      _row(context, Icons.notes, 'Notes', item.notes!),
                    _row(context, Icons.fingerprint, 'ID', item.id),
                  ],
                ),
              ),
            ),

            // ── Photos ────────────────────────────────────────────────
            if (item.imageUrls != null && item.imageUrls!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Photos (${item.imageUrls!.length})',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: item.imageUrls!.length,
                          itemBuilder: (_, i) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                item.imageUrls![i],
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                    width: 120,
                                    height: 120,
                                    color: scheme.surfaceContainerHighest,
                                    child: Icon(Icons.broken_image,
                                        color: scheme.onSurfaceVariant)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // ── Check-Out Card ────────────────────────────────────────────────────────
  Widget _checkOutCard(BuildContext context, VisitEntity item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Visit Actions',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700)),
            const Divider(height: 20),
            FilledButton.icon(
              onPressed: () => _showCheckOutDialog(context, item),
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Check Out'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCheckOutDialog(BuildContext context, VisitEntity item) {
    final summaryCtrl = TextEditingController();
    final outcomeCtrl = TextEditingController();
    String? selectedOutcomeStatus;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Check Out'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: summaryCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Discussion Summary',
                    hintText: 'What was discussed...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: outcomeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Outcome',
                    hintText: 'Result of the visit...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Outcome Status',
                    border: OutlineInputBorder(),
                  ),
                  value: selectedOutcomeStatus,
                  items: const [
                    DropdownMenuItem(
                        value: 'positive', child: Text('Positive')),
                    DropdownMenuItem(value: 'neutral', child: Text('Neutral')),
                    DropdownMenuItem(
                        value: 'negative', child: Text('Negative')),
                    DropdownMenuItem(
                        value: 'follow_up_needed',
                        child: Text('Follow-up Needed')),
                  ],
                  onChanged: (v) => setState(() => selectedOutcomeStatus = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                final updated = item.copyWith(
                  status: 'reviewed',
                  discussionSummary: summaryCtrl.text.trim().isNotEmpty
                      ? summaryCtrl.text.trim()
                      : null,
                  outcome: outcomeCtrl.text.trim().isNotEmpty
                      ? outcomeCtrl.text.trim()
                      : null,
                  outcomeStatus: selectedOutcomeStatus,
                );
                context
                    .read<VisitBloc>()
                    .add(VisitUpdateRequested(updated));
              },
              child: const Text('Check Out'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gpsRow(BuildContext context, VisitEntity item) {
    final scheme = Theme.of(context).colorScheme;
    final coords =
        '${item.gpsLat!.toStringAsFixed(4)}, ${item.gpsLng!.toStringAsFixed(4)}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Tooltip(
        message: 'Open in Map',
        child: InkWell(
          onTap: () => MapLauncher.open(
              lat: item.gpsLat!,
              lng: item.gpsLng!,
              label: item.businessName ?? 'Visit Location'),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            children: [
              Icon(Icons.gps_fixed, size: 20, color: scheme.primary),
              const SizedBox(width: 12),
              SizedBox(
                  width: 100,
                  child: Text('GPS',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant))),
              Expanded(
                child: Text(coords,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: scheme.primary,
                        decoration: TextDecoration.underline,
                        decorationColor: scheme.primary)),
              ),
              Icon(Icons.open_in_new, size: 14, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext c, IconData icon, String label, String value,
      {bool muted = false}) {
    final scheme = Theme.of(c).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon,
              size: 20,
              color: muted
                  ? scheme.onSurfaceVariant.withValues(alpha: 0.4)
                  : scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          SizedBox(
              width: 100,
              child: Text(label,
                  style: Theme.of(c)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant))),
          Expanded(
              child: Text(value,
                  style: Theme.of(c).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: muted
                          ? scheme.onSurfaceVariant.withValues(alpha: 0.45)
                          : null))),
        ],
      ),
    );
  }
}