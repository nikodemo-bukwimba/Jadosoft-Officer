import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/context/org_context.dart';
import '../enums/daily_report_form_node.dart';
import '../bloc/daily_report_bloc.dart';
import '../bloc/daily_report_event.dart';
import '../bloc/daily_report_state.dart';
import '../widgets/rich_text_field.dart';
import '../../domain/entities/daily_report_entity.dart';
import '../../domain/usecases/create_daily_report_usecase.dart';
import '../../../visit/presentation/bloc/visit_bloc.dart';
import '../../../visit/presentation/bloc/visit_event.dart';
import '../../../visit/presentation/bloc/visit_state.dart';

class DailyReportFormPage extends StatefulWidget {
  final DailyReportFormNode mode;
  final String? id;

  const DailyReportFormPage({
    super.key,
    this.mode = DailyReportFormNode.create,
    this.id,
  });

  @override
  State<DailyReportFormPage> createState() => _DailyReportFormPageState();
}

class _DailyReportFormPageState extends State<DailyReportFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _reportDateController = TextEditingController();
  final _keyOutcomesController = TextEditingController();
  final _challengesFacedController = TextEditingController();
  final _nextDayPlanController = TextEditingController();
  final _customBodyController = TextEditingController();

  List<Map<String, dynamic>> _visitedCustomers = [];
  bool _isSubmitting = false;
  bool _importingVisits = false;

  @override
  void initState() {
    super.initState();
    _reportDateController.text =
        DateTime.now().toIso8601String().split('T').first;

    // In edit mode, load existing report and pre-populate fields
    if (widget.mode == DailyReportFormNode.edit && widget.id != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context
            .read<DailyReportBloc>()
            .add(DailyReportLoadOneRequested(widget.id!));
      });
    }
  }

  @override
  void dispose() {
    _reportDateController.dispose();
    _keyOutcomesController.dispose();
    _challengesFacedController.dispose();
    _nextDayPlanController.dispose();
    _customBodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCreate = widget.mode == DailyReportFormNode.create;
    final theme = Theme.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<DailyReportBloc, DailyReportState>(
          listener: (context, state) {
            // ── Pre-populate form when editing ──────────────────
            if (state is DailyReportDetailLoaded &&
                widget.mode == DailyReportFormNode.edit) {
              final r = state.item;
              _reportDateController.text =
                  r.reportDate.toIso8601String().split('T').first;
              _keyOutcomesController.text = r.keyOutcomes ?? '';
              _challengesFacedController.text = r.challengesFaced ?? '';
              _nextDayPlanController.text = r.nextDayPlan ?? '';
              _customBodyController.text = r.customBody ?? '';
              if (r.visitedCustomers != null &&
                  r.visitedCustomers!.isNotEmpty) {
                setState(
                    () => _visitedCustomers = List.from(r.visitedCustomers!));
              }
            }

            if (state is DailyReportOperationSuccess) {
              setState(() => _isSubmitting = false);
              Navigator.of(context).pop(true);
            }
            if (state is DailyReportFailure) {
              setState(() => _isSubmitting = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: theme.colorScheme.error,
                ),
              );
            }
            if (state is DailyReportVisitsImported) {
              setState(() {
                _visitedCustomers = state.visitedCustomers;
                _importingVisits = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      '${state.visitedCustomers.length} visit(s) imported'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
        ),
        BlocListener<VisitBloc, VisitState>(
          listener: (context, state) {
            if (state is VisitListLoaded) {
              final today = DateTime.now();
              final todayVisits = state.items.where((v) {
                return v.checkInAt.year == today.year &&
                    v.checkInAt.month == today.month &&
                    v.checkInAt.day == today.day;
              }).toList();

              if (todayVisits.isEmpty) {
                // Visits loaded but none for today — stop spinner, inform user.
                setState(() => _importingVisits = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No visits recorded today to import.'),
                  ),
                );
                return;
              }

              context.read<DailyReportBloc>().add(
                    DailyReportImportVisitsRequested(todayVisits),
                  );
            }
            // VisitEmpty: API returned 0 visits at all (new officer / no history)
            if (state is VisitEmpty) {
              setState(() => _importingVisits = false);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No visits recorded today to import.'),
                ),
              );
            }
            if (state is VisitFailure) {
              setState(() => _importingVisits = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to load visits: ${state.message}'),
                  backgroundColor: theme.colorScheme.error,
                ),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(isCreate ? 'New Daily Report' : 'Edit Daily Report'),
          actions: [
            if (isCreate)
              _importingVisits
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : TextButton.icon(
                      onPressed: _importFromVisits,
                      icon: const Icon(Icons.download_outlined, size: 18),
                      label: const Text('Import Visits'),
                    ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Visit import banner
                if (_visitedCustomers.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withOpacity(
                        0.4,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.colorScheme.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${_visitedCustomers.length} visit${_visitedCustomers.length == 1 ? '' : 's'} imported. You can edit details below.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _visitedCustomers = []),
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  ),

                // Report date
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      _reportDateController.text =
                          picked.toIso8601String().split('T').first;
                    }
                  },
                  child: AbsorbPointer(
                    child: TextFormField(
                      controller: _reportDateController,
                      decoration: const InputDecoration(
                        labelText: 'Report Date',
                        suffixIcon: Icon(Icons.calendar_today),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Date is required'
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Visited customers (imported or manual summary)
                if (_visitedCustomers.isNotEmpty) ...[
                  Text(
                    'Visited Customers',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._visitedCustomers.asMap().entries.map(
                        (entry) => _VisitCustomerEditor(
                          index: entry.key,
                          data: entry.value,
                          onChanged: (updated) {
                            setState(
                                () => _visitedCustomers[entry.key] = updated);
                          },
                          onRemove: () {
                            setState(
                                () => _visitedCustomers.removeAt(entry.key));
                          },
                        ),
                      ),
                  const SizedBox(height: 8),
                ],

                // Report body fields with rich text
                RichTextField(
                  controller: _keyOutcomesController,
                  label: 'Key Outcomes',
                  hint:
                      'e.g.\n1. Secured supply agreement with Mbeya Dawa\n2. Introduced new antibiotic range',
                  minLines: 4,
                  maxLines: 10,
                ),
                const SizedBox(height: 16),
                RichTextField(
                  controller: _challengesFacedController,
                  label: 'Challenges Faced',
                  hint:
                      'e.g.\n- Traffic delays caused 30 min late arrival\n- Customer requested competitor comparison',
                  minLines: 3,
                  maxLines: 8,
                ),
                const SizedBox(height: 16),
                RichTextField(
                  controller: _nextDayPlanController,
                  label: 'Next Day Plan',
                  hint:
                      'e.g.\n1. Visit 3 pharmacies in Uyole\n2. Follow up on Mbeya Dawa pricing proposal',
                  minLines: 3,
                  maxLines: 8,
                ),
                const SizedBox(height: 16),
                RichTextField(
                  controller: _customBodyController,
                  label: 'Additional Notes (optional)',
                  hint: 'Any extra context not covered above',
                  minLines: 3,
                  maxLines: 8,
                  highlight: true,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isCreate ? 'Save Draft' : 'Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _importFromVisits() {
    setState(() => _importingVisits = true);
    context.read<VisitBloc>().add(VisitLoadAllRequested());
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final officerId = GetIt.instance<OrgContext>().actorId ?? '';

    if (widget.mode == DailyReportFormNode.edit && widget.id != null) {
      // Edit mode — update existing report
      context.read<DailyReportBloc>().add(
            DailyReportUpdateRequested(
              DailyReportEntity(
                id: widget.id!,
                officerId: officerId,
                reportDate: DateTime.tryParse(_reportDateController.text) ??
                    DateTime.now(),
                keyOutcomes: _keyOutcomesController.text.trim().isEmpty
                    ? null
                    : _keyOutcomesController.text.trim(),
                challengesFaced: _challengesFacedController.text.trim().isEmpty
                    ? null
                    : _challengesFacedController.text.trim(),
                nextDayPlan: _nextDayPlanController.text.trim().isEmpty
                    ? null
                    : _nextDayPlanController.text.trim(),
                customBody: _customBodyController.text.trim().isEmpty
                    ? null
                    : _customBodyController.text.trim(),
                visitedCustomers:
                    _visitedCustomers.isEmpty ? null : _visitedCustomers,
                isCustomized: _customBodyController.text.trim().isNotEmpty,
                status: 'rejected', // still rejected until submitted
                createdAt: DateTime.now(),
              ),
            ),
          );
    } else {
      // Create mode — existing flow
      context.read<DailyReportBloc>().add(
            DailyReportCreateRequested(
              CreateDailyReportParams(
                officerId: officerId,
                reportDate: DateTime.tryParse(_reportDateController.text) ??
                    DateTime.now(),
                keyOutcomes: _keyOutcomesController.text.trim().isEmpty
                    ? null
                    : _keyOutcomesController.text.trim(),
                challengesFaced: _challengesFacedController.text.trim().isEmpty
                    ? null
                    : _challengesFacedController.text.trim(),
                nextDayPlan: _nextDayPlanController.text.trim().isEmpty
                    ? null
                    : _nextDayPlanController.text.trim(),
                customBody: _customBodyController.text.trim().isEmpty
                    ? null
                    : _customBodyController.text.trim(),
                visitedCustomers:
                    _visitedCustomers.isEmpty ? null : _visitedCustomers,
              ),
            ),
          );
    }
  }
}

// ── Per-visit editor card ──────────────────────────────────────────────────

class _VisitCustomerEditor extends StatefulWidget {
  final int index;
  final Map<String, dynamic> data;
  final ValueChanged<Map<String, dynamic>> onChanged;
  final VoidCallback onRemove;

  const _VisitCustomerEditor({
    required this.index,
    required this.data,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<_VisitCustomerEditor> createState() => _VisitCustomerEditorState();
}

class _VisitCustomerEditorState extends State<_VisitCustomerEditor> {
  late final TextEditingController _discussionController;
  late final TextEditingController _notesController;
  bool _expanded = true;

  @override
  void initState() {
    super.initState();
    _discussionController = TextEditingController(
      text: widget.data['discussionSummary'] as String? ?? '',
    );
    _notesController = TextEditingController(
      text: widget.data['visitNotes'] as String? ?? '',
    );
    _discussionController.addListener(_onChanged);
    _notesController.addListener(_onChanged);
  }

  void _onChanged() {
    widget.onChanged({
      ...widget.data,
      'discussionSummary': _discussionController.text,
      'visitNotes': _notesController.text,
    });
  }

  @override
  void dispose() {
    _discussionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = widget.data['customerBusinessName'] as String? ??
        'Visit ${widget.index + 1}';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.35),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      '${widget.index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (widget.data['visitTime'] != null)
                    Text(
                      widget.data['visitTime'] as String,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: theme.colorScheme.outline,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      size: 16,
                      color: theme.colorScheme.error,
                    ),
                    onPressed: widget.onRemove,
                    tooltip: 'Remove visit',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Read-only imported fields
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      if ((widget.data['customerPhone'] as String? ?? '')
                          .isNotEmpty)
                        _InfoChip(
                          icon: Icons.phone_outlined,
                          label: widget.data['customerPhone'] as String,
                        ),
                      if ((widget.data['customerGpsLat'] as String? ?? '')
                          .isNotEmpty)
                        _InfoChip(
                          icon: Icons.location_on_outlined,
                          label:
                              '${widget.data['customerGpsLat']}, ${widget.data['customerGpsLng']}',
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Editable fields with rich text
                  RichTextField(
                    controller: _discussionController,
                    label: 'Discussion Summary',
                    hint: 'What was discussed?',
                    minLines: 3,
                    maxLines: 6,
                  ),
                  const SizedBox(height: 12),
                  RichTextField(
                    controller: _notesController,
                    label: 'Visit Notes',
                    hint: 'Follow-up actions, observations',
                    minLines: 2,
                    maxLines: 4,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: theme.colorScheme.outline),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
