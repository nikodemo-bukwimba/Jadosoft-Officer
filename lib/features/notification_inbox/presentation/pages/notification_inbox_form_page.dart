import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/notification_inbox_bloc.dart';
import '../bloc/notification_inbox_event.dart';
import '../bloc/notification_inbox_state.dart';
import '../../domain/usecases/create_notification_inbox_usecase.dart';

enum NotificationInboxFormMode { create, edit }

class NotificationInboxFormPage extends StatefulWidget {
  final NotificationInboxFormMode mode;
  final String? id;

  const NotificationInboxFormPage({
    super.key,
    this.mode = NotificationInboxFormMode.create,
    this.id,
  });

  @override
  State<NotificationInboxFormPage> createState() => _NotificationInboxFormPageState();
}

class _NotificationInboxFormPageState extends State<NotificationInboxFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _typeController = TextEditingController();
  bool _isReadValue = false;
  final _actionUrlController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _typeController.dispose();
    _actionUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCreate = widget.mode == NotificationInboxFormMode.create;

    return Scaffold(
      appBar: AppBar(
        title: Text(isCreate ? 'New Notifications' : 'Edit Notifications'),
      ),
      body: BlocListener<NotificationInboxBloc, NotificationInboxState>(
        listener: (context, state) {
          if (state is NotificationInboxOperationSuccess) {
            setState(() => _isSubmitting = false);
            Navigator.of(context).pop(true);
          }
          if (state is NotificationInboxFailure) {
            setState(() => _isSubmitting = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _bodyController,
                  decoration: const InputDecoration(
                    labelText: 'Body',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _typeController,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Is Read'),
                  value: _isReadValue,
                  onChanged: (v) => setState(() => _isReadValue = v),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _actionUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Action Url',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isCreate ? 'Create Notifications' : 'Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    context.read<NotificationInboxBloc>().add(
      NotificationInboxCreateRequested(
        CreateNotificationInboxParams(
        title: _titleController.text,
        body: _bodyController.text,
        type: _typeController.text,
        isRead: _isReadValue,
        actionUrl: _actionUrlController.text,
        ),
      ),
    );
  }
}
