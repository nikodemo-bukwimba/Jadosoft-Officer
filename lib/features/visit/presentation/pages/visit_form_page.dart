// === FILE: lib/features/visit/presentation/pages/visit_form_page.dart ===
// Officer App version — real check-in form replacing the admin info screen.
// Officers use this to start a new visit (check-in).

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../enums/visit_form_node.dart';
import '../bloc/visit_bloc.dart';
import '../bloc/visit_event.dart';
import '../bloc/visit_state.dart';
import '../../domain/usecases/create_visit_usecase.dart';

class VisitFormPage extends StatefulWidget {
  final VisitFormNode mode;
  final String? id;

  const VisitFormPage({
    super.key,
    this.mode = VisitFormNode.create,
    this.id,
  });

  @override
  State<VisitFormPage> createState() => _VisitFormPageState();
}

class _VisitFormPageState extends State<VisitFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _customerIdCtrl = TextEditingController();
  final _objectiveCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _visitType = 'routine';

  static const _visitTypes = [
    ('routine', 'Routine'),
    ('follow_up', 'Follow-up'),
    ('promotional', 'Promotional'),
    ('collection', 'Collection'),
    ('urgent', 'Urgent'),
  ];

  @override
  void dispose() {
    _customerIdCtrl.dispose();
    _objectiveCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<VisitBloc>().add(
          VisitCreateRequested(
            CreateVisitParams(
              customerId: _customerIdCtrl.text.trim(),
              officerId: '',        // resolved server-side from auth token
              visitDate: DateTime.now(),
              visitType: _visitType,
              objective: _objectiveCtrl.text.trim().isNotEmpty
                  ? _objectiveCtrl.text.trim()
                  : null,
              notes: _notesCtrl.text.trim().isNotEmpty
                  ? _notesCtrl.text.trim()
                  : null,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode == VisitFormNode.create
            ? 'Check In'
            : 'Edit Visit'),
      ),
      body: BlocConsumer<VisitBloc, VisitState>(
        listener: (c, s) {
          if (s is VisitOperationSuccess) {
            ScaffoldMessenger.of(c)
                .showSnackBar(SnackBar(content: Text(s.message)));
            Navigator.of(c).pop();
          }
          if (s is VisitFailure) {
            ScaffoldMessenger.of(c).showSnackBar(
              SnackBar(
                  content: Text(s.message), backgroundColor: scheme.error),
            );
          }
        },
        builder: (c, s) {
          if (s is VisitLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Info banner ─────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: scheme.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your GPS location will be recorded at check-in.',
                            style: tt.bodySmall
                                ?.copyWith(color: scheme.onPrimaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Customer ID ─────────────────────────────────────
                  TextFormField(
                    controller: _customerIdCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Customer ID *',
                      hintText: 'Enter customer ULID',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.store_outlined),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Customer is required'
                            : null,
                  ),
                  const SizedBox(height: 16),

                  // ── Visit Type ──────────────────────────────────────
                  DropdownButtonFormField<String>(
                    value: _visitType,
                    decoration: const InputDecoration(
                      labelText: 'Visit Type',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: _visitTypes
                        .map((t) => DropdownMenuItem(
                              value: t.$1,
                              child: Text(t.$2),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _visitType = v!),
                  ),
                  const SizedBox(height: 16),

                  // ── Objective ───────────────────────────────────────
                  TextFormField(
                    controller: _objectiveCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Objective',
                      hintText: 'Purpose of this visit...',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),

                  // ── Notes ───────────────────────────────────────────
                  TextFormField(
                    controller: _notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Any additional notes...',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 32),

                  // ── Submit ──────────────────────────────────────────
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.login),
                    label: const Text('Check In'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}