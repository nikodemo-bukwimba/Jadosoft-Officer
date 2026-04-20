import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/customer/domain/entities/customer_entity.dart';
import '../../../../features/customer/presentation/bloc/customer_bloc.dart';
import '../../../../features/customer/presentation/bloc/customer_event.dart';
import '../../../../features/customer/presentation/bloc/customer_state.dart';
import '../enums/weekly_plan_form_node.dart';
import '../bloc/weekly_plan_bloc.dart';
import '../bloc/weekly_plan_event.dart';
import '../bloc/weekly_plan_state.dart';
import '../../domain/entities/weekly_plan_entity.dart';
import '../../domain/usecases/create_weekly_plan_usecase.dart';
import '../../domain/value_objects/weekly_plan_status.dart';

class WeeklyPlanFormPage extends StatefulWidget {
  final WeeklyPlanFormNode mode;
  final String? id;
  const WeeklyPlanFormPage({
    super.key,
    this.mode = WeeklyPlanFormNode.create,
    this.id,
  });
  @override
  State<WeeklyPlanFormPage> createState() => _WeeklyPlanFormPageState();
}

class _WeeklyPlanFormPageState extends State<WeeklyPlanFormPage> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _weekStartDate;
  final _objectivesCtl = TextEditingController();
  final _notesCtl = TextEditingController();
  final List<_ItemDraft> _items = [];
  bool _isSubmitting = false, _fieldsPopulated = false;
  bool get _isEdit => widget.mode == WeeklyPlanFormNode.edit;

  @override
  void initState() {
    super.initState();
    context.read<CustomerBloc>().add(CustomerLoadAllRequested());
  }

  @override
  void dispose() {
    _objectivesCtl.dispose();
    _notesCtl.dispose();
    super.dispose();
  }

  void _populate(WeeklyPlanDetailLoaded s) {
    if (_isEdit && !_fieldsPopulated) {
      final st = WeeklyPlanStatusX.fromString(s.item.status);
      if (st != WeeklyPlanStatus.draft && st != WeeklyPlanStatus.rejected) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(context).pop();
        });
        return;
      }
      _weekStartDate = s.item.weekStartDate;
      _objectivesCtl.text = s.item.objectives ?? '';
      _notesCtl.text = s.item.notes ?? '';
      _items.clear();
      for (final item in s.item.items) {
        _items.add(
          _ItemDraft(
            customerId: item.customerId,
            customerName: item.customerName,
            title: item.title,
            objective: item.objective,
            plannedDate: item.plannedDate,
            notes: item.notes,
          ),
        );
      }
      _fieldsPopulated = true;
    }
  }

  // Force selection to the Monday of the picked week
  Future<void> _pickWeekStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _weekStartDate ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      helpText: 'Select any day — week starts Monday',
    );
    if (picked != null) {
      final monday = picked.subtract(Duration(days: picked.weekday - 1));
      setState(() => _weekStartDate = monday);
    }
  }

  String _fmtDate(DateTime? d) =>
      d != null ? '${d.day}/${d.month}/${d.year}' : 'Select week start date';

  String _fmtDateShort(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Plan' : 'New Weekly Plan')),
      body: BlocListener<WeeklyPlanBloc, WeeklyPlanState>(
        listener: (c, s) {
          if (s is WeeklyPlanDetailLoaded) {
            setState(() => _populate(s));
          }
          if (s is WeeklyPlanOperationSuccess) {
            setState(() => _isSubmitting = false);
            Navigator.of(c).pop(true);
          }
          if (s is WeeklyPlanFailure) {
            setState(() => _isSubmitting = false);
            ScaffoldMessenger.of(c).showSnackBar(
              SnackBar(content: Text(s.message), backgroundColor: scheme.error),
            );
          }
        },
        child: BlocBuilder<WeeklyPlanBloc, WeeklyPlanState>(
          builder: (c, s) {
            if (_isEdit && s is WeeklyPlanLoading && !_fieldsPopulated) {
              return const Center(child: CircularProgressIndicator());
            }
            return Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal:
                      isWide ? MediaQuery.of(context).size.width * 0.1 : 16,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Week Start ──────────────────────
                      InkWell(
                        onTap: _pickWeekStart,
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Week Starting (Monday)',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.date_range),
                            suffixText: _weekStartDate != null
                                ? 'ends ${_fmtDateShort(_weekStartDate!.add(const Duration(days: 6)))}'
                                : null,
                          ),
                          child: Text(
                            _fmtDate(_weekStartDate),
                            style: _weekStartDate != null
                                ? null
                                : Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                          ),
                        ),
                      ),
                      if (_weekStartDate == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 12),
                          child: Text(
                            'Week start date is required',
                            style: TextStyle(color: scheme.error, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),

                      // ── Objectives ──────────────────────
                      TextFormField(
                        controller: _objectivesCtl,
                        decoration: const InputDecoration(
                          labelText: 'Objectives / Planned Activities',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.task_outlined),
                          hintText: 'What do you plan to achieve this week?',
                        ),
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      const SizedBox(height: 16),

                      // ── Notes ───────────────────────────
                      TextFormField(
                        controller: _notesCtl,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.notes_outlined),
                        ),
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      const SizedBox(height: 24),

                      // ── Items ───────────────────────────
                      _ItemsSection(
                        items: _items,
                        weekStart: _weekStartDate,
                        onChanged: () => setState(() {}),
                      ),
                      const SizedBox(height: 32),

                      // ── Submit ──────────────────────────
                      FilledButton.icon(
                        onPressed: _isSubmitting ? null : _submit,
                        icon: _isSubmitting
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(_isEdit ? Icons.save : Icons.calendar_month),
                        label: Text(_isEdit ? 'Save Changes' : 'Create Plan'),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _submit() {
    if (_weekStartDate == null) {
      setState(() {}); // trigger inline error display
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a week start date')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final itemEntities = _items
        .where((i) =>
            i.plannedDate != null &&
            (i.customerId != null || (i.title != null && i.title!.isNotEmpty)))
        .map(
          (i) => WeeklyPlanItemEntity(
            customerId: i.customerId,
            customerName: i.customerName,
            title: i.title,
            objective: i.objective,
            plannedDate: i.plannedDate!,
            notes: i.notes,
          ),
        )
        .toList();

    if (_isEdit) {
      final s = context.read<WeeklyPlanBloc>().state;
      if (s is WeeklyPlanDetailLoaded) {
        context.read<WeeklyPlanBloc>().add(
              WeeklyPlanUpdateRequested(
                s.item.copyWith(
                  weekStartDate: _weekStartDate,
                  weekEndDate: _weekStartDate!.add(const Duration(days: 6)),
                  objectives: _objectivesCtl.text.trim(),
                  notes: _notesCtl.text.trim(),
                  items: itemEntities,
                ),
              ),
            );
      }
    } else {
      context.read<WeeklyPlanBloc>().add(
            WeeklyPlanCreateRequested(
              CreateWeeklyPlanParams(
                weekStartDate: _weekStartDate!,
                objectives: _objectivesCtl.text.trim(),
                notes: _notesCtl.text.trim(),
                items: itemEntities,
              ),
            ),
          );
    }
  }
}

// ── Item draft model ─────────────────────────────────────────
class _ItemDraft {
  String? customerId;
  String? customerName;
  String? title;
  String? objective;
  DateTime? plannedDate;
  String? notes;
  _ItemDraft({
    this.customerId,
    this.customerName,
    this.title,
    this.objective,
    this.plannedDate,
    this.notes,
  });
}

// ── Items section widget ─────────────────────────────────────
class _ItemsSection extends StatelessWidget {
  final List<_ItemDraft> items;
  final DateTime? weekStart;
  final VoidCallback onChanged;

  const _ItemsSection({
    required this.items,
    required this.weekStart,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Planned Visits / Activities',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                items.add(_ItemDraft(plannedDate: weekStart));
                onChanged();
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No items added — optional',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ...items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return _ItemCard(
            item: item,
            index: i,
            weekStart: weekStart,
            onRemove: () {
              items.removeAt(i);
              onChanged();
            },
            onChanged: onChanged,
          );
        }),
      ],
    );
  }
}

// ── Single item card ─────────────────────────────────────────
class _ItemCard extends StatefulWidget {
  final _ItemDraft item;
  final int index;
  final DateTime? weekStart;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const _ItemCard({
    required this.item,
    required this.index,
    required this.weekStart,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  State<_ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<_ItemCard> {
  late final TextEditingController _titleCtl;
  late final TextEditingController _objectiveCtl;
  late final TextEditingController _notesCtl;

  @override
  void initState() {
    super.initState();
    _titleCtl = TextEditingController(text: widget.item.title ?? '');
    _objectiveCtl = TextEditingController(text: widget.item.objective ?? '');
    _notesCtl = TextEditingController(text: widget.item.notes ?? '');
  }

  @override
  void dispose() {
    _titleCtl.dispose();
    _objectiveCtl.dispose();
    _notesCtl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final first = widget.weekStart ?? DateTime.now();
    final last = first.add(const Duration(days: 6));
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.item.plannedDate ?? first,
      firstDate: first,
      lastDate: last,
      helpText: 'Pick a day within this week',
    );
    if (picked != null) {
      setState(() => widget.item.plannedDate = picked);
      widget.onChanged();
    }
  }

  String _fmtDate(DateTime? d) =>
      d != null ? '${d.day}/${d.month}/${d.year}' : 'Pick date';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    '${widget.index + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Item ${widget.index + 1}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.close, size: 18, color: scheme.error),
                  onPressed: widget.onRemove,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Customer picker
            BlocBuilder<CustomerBloc, CustomerState>(
              builder: (context, state) {
                if (state is CustomerLoading || state is CustomerInitial) {
                  return const SizedBox(
                    height: 56,
                    child: Center(child: LinearProgressIndicator()),
                  );
                }
                if (state is CustomerFailure) {
                  return InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Customer (optional)',
                      border: OutlineInputBorder(),
                      isDense: true,
                      errorText: 'Could not load customers',
                    ),
                    child: const Text('—'),
                  );
                }
                final customers = state is CustomerListLoaded
                    ? state.items
                    : <CustomerEntity>[];
                return DropdownButtonFormField<String>(
                  value: widget.item.customerId,
                  decoration: const InputDecoration(
                    labelText: 'Customer (optional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.store_outlined),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('— No specific customer —'),
                    ),
                    ...customers.map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      widget.item.customerId = v;
                      widget.item.customerName = v == null
                          ? null
                          : customers.firstWhere((c) => c.id == v).name;
                    });
                    widget.onChanged();
                  },
                );
              },
            ),
            const SizedBox(height: 10),

            // Date picker
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Planned Date *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.event),
                  isDense: true,
                ),
                child: Text(_fmtDate(widget.item.plannedDate)),
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _titleCtl,
              decoration: InputDecoration(
                labelText: widget.item.customerId == null
                    ? 'Title (required when no customer)'
                    : 'Title (optional)',
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              textCapitalization: TextCapitalization.sentences,
              onChanged: (v) {
                widget.item.title = v.trim().isEmpty ? null : v;
                widget.onChanged();
              },
            ),
            const SizedBox(height: 10),

            // Objective
            TextField(
              controller: _objectiveCtl,
              decoration: const InputDecoration(
                labelText: 'Item Objective (optional)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (v) {
                widget.item.objective = v.trim().isEmpty ? null : v;
                widget.onChanged();
              },
            ),
            const SizedBox(height: 10),

            // Notes
            TextField(
              controller: _notesCtl,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              textCapitalization: TextCapitalization.sentences,
              onChanged: (v) {
                widget.item.notes = v.trim().isEmpty ? null : v;
                widget.onChanged();
              },
            ),
            if (widget.item.customerId == null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Items without a customer will be saved as plan notes only.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
