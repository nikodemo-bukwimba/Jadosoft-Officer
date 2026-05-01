// === FILE: lib/features/visit/presentation/pages/visit_detail_page.dart ===
// Aligned to the real API. Shows exactly what the API returns.
// Real statuses: in_progress | completed | cancelled
// No fake admin review/flag UI — those endpoints don't exist.
// Officer can: check out (if in_progress), upload photos (if in_progress).

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/visit_entity.dart';
import '../../domain/value_objects/visit_status.dart';
import '../bloc/visit_bloc.dart';
import '../bloc/visit_event.dart';
import '../bloc/visit_state.dart';
import '../widgets/visit_image_viewer.dart';
import '../../../../core/utils/map_launcher.dart';
import '../../domain/usecases/visit_usecases.dart';
import '../../../../core/widgets/rich_text_field.dart';

class VisitDetailPage extends StatelessWidget {
  final String visitId;
  const VisitDetailPage({super.key, required this.visitId});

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
          if (s is VisitPhotoUploadSuccess) {
            ScaffoldMessenger.of(c).showSnackBar(
              const SnackBar(content: Text('Photo uploaded.')),
            );
          }
          if (s is VisitFailure) {
            ScaffoldMessenger.of(c).showSnackBar(
              SnackBar(content: Text(s.message), backgroundColor: scheme.error),
            );
          }
        },
        builder: (c, s) {
          if (s is VisitPhotoUploading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Uploading photo...'),
                ],
              ),
            );
          }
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
    final displayName = item.customerName ?? 'Unknown Customer';
    final officerDisplay = item.officerName ?? item.officerActorId;
    final hasCheckInGps =
        item.checkInLatitude != null && item.checkInLongitude != null;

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
            // ── Header ──────────────────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: st.color.withValues(alpha: 0.15),
                      child: Icon(st.icon, color: st.color, size: 28),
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
                          const SizedBox(height: 4),
                          Text(
                            'Officer: $officerDisplay',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.visitType.replaceAll('_', ' ').toUpperCase(),
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurfaceVariant,
                                letterSpacing: 0.5),
                          ),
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

            // ── Officer Actions (check-out + add photo) ──────────────────
            if (st.canCheckOut) ...[
              _actionsCard(context, item),
              const SizedBox(height: 12),
            ],

            // ── Objective ────────────────────────────────────────────────
            if (item.objective != null && item.objective!.isNotEmpty) ...[
              _sectionCard(
                context,
                title: 'Objective',
                child: Text(item.objective!,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(height: 1.5)),
              ),
              const SizedBox(height: 12),
            ],

            // ── Discussion Summary ────────────────────────────────────────
            if (item.discussionSummary != null &&
                item.discussionSummary!.isNotEmpty) ...[
              _sectionCard(
                context,
                title: 'Discussion Summary',
                child: Text(item.discussionSummary!,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(height: 1.5)),
              ),
              const SizedBox(height: 12),
            ],

            // ── Outcome ──────────────────────────────────────────────────
            if (item.outcome != null ||
                item.outcomeStatus != null ||
                item.durationMinutes != null) ...[
              _sectionCard(
                context,
                title: 'Outcome',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
              const SizedBox(height: 12),
            ],

            // ── Follow-up ─────────────────────────────────────────────────
            if (item.followUpDate != null || item.followUpNotes != null) ...[
              _sectionCard(
                context,
                title: 'Follow-up',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.followUpDate != null)
                      _row(context, Icons.event, 'Date',
                          '${item.followUpDate!.day}/${item.followUpDate!.month}/${item.followUpDate!.year}'),
                    if (item.followUpNotes != null &&
                        item.followUpNotes!.isNotEmpty)
                      _row(context, Icons.notes, 'Notes', item.followUpNotes!),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // ── Products promoted ─────────────────────────────────────────
            if (item.products.isNotEmpty) ...[
              _sectionCard(
                context,
                title: 'Products (${item.products.length})',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: item.products.map((p) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.medication_outlined,
                              size: 18, color: scheme.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.productName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13)),
                                Row(
                                  children: [
                                    _badge(
                                        context,
                                        p.action.replaceAll('_', ' '),
                                        scheme.primary),
                                    if (p.samplesGiven != null &&
                                        p.samplesGiven! > 0) ...[
                                      const SizedBox(width: 8),
                                      _badge(
                                          context,
                                          '${p.samplesGiven} samples',
                                          Colors.teal),
                                    ],
                                  ],
                                ),
                                if (p.customerFeedback != null &&
                                    p.customerFeedback!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(p.customerFeedback!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              color: scheme.onSurfaceVariant)),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // ── Visit Information ─────────────────────────────────────────
            _sectionCard(
              context,
              title: 'Visit Information',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row(context, Icons.store, 'Customer', displayName),
                  _row(context, Icons.badge, 'Officer', officerDisplay),
                  _row(
                    context,
                    Icons.login,
                    'Check-in',
                    _formatDt(item.checkInAt),
                  ),
                  if (item.checkOutAt != null)
                    _row(context, Icons.logout, 'Check-out',
                        _formatDt(item.checkOutAt!)),
                  if (hasCheckInGps)
                    _gpsRow(context, item.checkInLatitude!,
                        item.checkInLongitude!, displayName, 'Check-in GPS')
                  else
                    _row(context, Icons.gps_not_fixed_outlined, 'Check-in GPS',
                        'Not recorded',
                        muted: true),
                  if (item.notes != null && item.notes!.isNotEmpty)
                    _row(context, Icons.notes, 'Notes', item.notes!),
                  _row(context, Icons.fingerprint, 'Visit ID', item.id),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Photos ────────────────────────────────────────────────────
            _photosCard(context, item),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // ── Actions card (check-out + add photo) ──────────────────────────────────
  Widget _actionsCard(BuildContext context, VisitEntity item) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Visit Actions',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: scheme.primary, fontWeight: FontWeight.w700)),
            const Divider(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => _showCheckOutDialog(context, item),
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Check Out'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _addPhoto(context, item.id),
                  icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                  label: const Text('Add Photo'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Photos card ───────────────────────────────────────────────────────────
  Widget _photosCard(BuildContext context, VisitEntity item) {
    final scheme = Theme.of(context).colorScheme;
    final photos = item.photoUrls;
    final canAdd = item.isInProgress;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Photos${photos.isNotEmpty ? ' (${photos.length})' : ''}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: scheme.primary, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (canAdd)
                  TextButton.icon(
                    onPressed: () => _addPhoto(context, item.id),
                    icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                    label: const Text('Add'),
                  ),
              ],
            ),
            if (photos.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: photos.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => VisitImageViewer.show(
                      context,
                      imageUrls: photos,
                      initialIndex: i,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          children: [
                            Image.network(
                              photos[i],
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                              loadingBuilder: (_, child, progress) {
                                if (progress == null) return child;
                                return Container(
                                  width: 120,
                                  height: 120,
                                  color: scheme.surfaceContainerHighest,
                                  child: const Center(
                                      child: CircularProgressIndicator()),
                                );
                              },
                              errorBuilder: (_, __, ___) => Container(
                                width: 120,
                                height: 120,
                                color: scheme.surfaceContainerHighest,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.broken_image,
                                        color: scheme.onSurfaceVariant),
                                    const SizedBox(height: 4),
                                    Text('Error',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall),
                                  ],
                                ),
                              ),
                            ),
                            // Tap hint overlay
                            Positioned(
                              bottom: 4,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: Colors.black45,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Icon(Icons.zoom_in,
                                    size: 14, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                canAdd
                    ? 'No photos yet. Tap "Add" to upload.'
                    : 'No photos were uploaded for this visit.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.7)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Add photo from detail page ────────────────────────────────────────────
  Future<void> _addPhoto(BuildContext context, String visitId) async {
    final picker = ImagePicker();
    await showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                final picked = await picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 70, // ← was 85
                  maxWidth: 1280, // ← add
                  maxHeight: 1280, // ← add
                );
                if (picked != null && context.mounted) {
                  context.read<VisitBloc>().add(VisitUploadPhotoRequested(
                      visitId: visitId, file: File(picked.path)));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final picked = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 70, // ← was 85
                  maxWidth: 1280, // ← add
                  maxHeight: 1280, // ← add
                );
                if (picked != null && context.mounted) {
                  context.read<VisitBloc>().add(VisitUploadPhotoRequested(
                      visitId: visitId, file: File(picked.path)));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Check-out dialog ──────────────────────────────────────────────────────
  void _showCheckOutDialog(BuildContext context, VisitEntity item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _CheckOutSheet(
        item: item,
        onSubmit: (params) {
          context.read<VisitBloc>().add(VisitCheckOutRequested(params));
        },
      ),
    );
  }
  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _sectionCard(BuildContext context,
      {required String title, required Widget child}) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: scheme.primary, fontWeight: FontWeight.w700)),
            const Divider(height: 20),
            child,
          ],
        ),
      ),
    );
  }

  Widget _badge(BuildContext context, String label, Color color) => Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w600, color: color)),
      );

  Widget _gpsRow(BuildContext context, double lat, double lng, String label,
      String rowLabel) {
    final scheme = Theme.of(context).colorScheme;
    final coords = '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Tooltip(
        message: 'Open in Map',
        child: InkWell(
          onTap: () => MapLauncher.open(lat: lat, lng: lng, label: label),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            children: [
              Icon(Icons.gps_fixed, size: 20, color: scheme.primary),
              const SizedBox(width: 12),
              SizedBox(
                  width: 100,
                  child: Text(rowLabel,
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

  String _formatDt(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}  '
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}';
}

class _CheckOutSheet extends StatefulWidget {
  final VisitEntity item;
  final void Function(CheckOutParams) onSubmit;

  const _CheckOutSheet({required this.item, required this.onSubmit});

  @override
  State<_CheckOutSheet> createState() => _CheckOutSheetState();
}

class _CheckOutSheetState extends State<_CheckOutSheet> {
  late final TextEditingController _summaryCtrl;
  late final TextEditingController _outcomeCtrl;
  late final TextEditingController _followUpCtrl;
  late final TextEditingController _notesCtrl;
  String? _outcomeStatus;

  @override
  void initState() {
    super.initState();
    _summaryCtrl =
        TextEditingController(text: widget.item.discussionSummary ?? '');
    _outcomeCtrl = TextEditingController(text: widget.item.outcome ?? '');
    _followUpCtrl =
        TextEditingController(text: widget.item.followUpNotes ?? '');
    _notesCtrl = TextEditingController(text: widget.item.notes ?? '');
    _outcomeStatus = widget.item.outcomeStatus;
  }

  @override
  void dispose() {
    _summaryCtrl.dispose();
    _outcomeCtrl.dispose();
    _followUpCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onSubmit(
      CheckOutParams(
        visitId: widget.item.id,
        discussionSummary: _summaryCtrl.text.trim().isNotEmpty
            ? _summaryCtrl.text.trim()
            : null,
        outcome: _outcomeCtrl.text.trim().isNotEmpty
            ? _outcomeCtrl.text.trim()
            : null,
        outcomeStatus: _outcomeStatus,
        followUpNotes: _followUpCtrl.text.trim().isNotEmpty
            ? _followUpCtrl.text.trim()
            : null,
        notes:
            _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      // Shift sheet up when keyboard appears
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Handle bar ───────────────────────────────────────
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Text(
              'Check Out',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),

            // ── Discussion Summary ───────────────────────────────
            RichTextField(
              controller: _summaryCtrl,
              label: 'Discussion Summary',
              hint: 'What was discussed during the visit...',
              minLines: 3,
              maxLines: 8,
            ),
            const SizedBox(height: 16),

            // ── Outcome ─────────────────────────────────────────
            RichTextField(
              controller: _outcomeCtrl,
              label: 'Outcome',
              hint: 'Result of the visit...',
              minLines: 2,
              maxLines: 5,
            ),
            const SizedBox(height: 16),

            // ── Outcome Status ───────────────────────────────────
            DropdownButtonFormField<String>(
              value: _outcomeStatus,
              decoration: const InputDecoration(
                labelText: 'Outcome Status',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'positive', child: Text('Positive')),
                DropdownMenuItem(value: 'neutral', child: Text('Neutral')),
                DropdownMenuItem(value: 'negative', child: Text('Negative')),
                DropdownMenuItem(
                    value: 'follow_up_needed', child: Text('Follow-up Needed')),
              ],
              onChanged: (v) => setState(() => _outcomeStatus = v),
            ),
            const SizedBox(height: 16),

            // ── Follow-up Notes ──────────────────────────────────
            RichTextField(
              controller: _followUpCtrl,
              label: 'Follow-up Notes (optional)',
              hint: 'Actions needed before next visit...',
              minLines: 2,
              maxLines: 5,
              highlight: true,
            ),
            const SizedBox(height: 16),

            // ── Additional Notes ─────────────────────────────────
            RichTextField(
              controller: _notesCtrl,
              label: 'Additional Notes (optional)',
              hint: 'Any other observations...',
              minLines: 2,
              maxLines: 5,
            ),
            const SizedBox(height: 24),

            // ── Actions ──────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Complete Visit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
