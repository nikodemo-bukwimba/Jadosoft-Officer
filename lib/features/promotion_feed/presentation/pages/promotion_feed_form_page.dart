import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/promotion_feed_bloc.dart';
import '../bloc/promotion_feed_event.dart';
import '../bloc/promotion_feed_state.dart';
import '../../domain/usecases/create_promotion_feed_usecase.dart';

enum PromotionFeedFormMode { create, edit }

class PromotionFeedFormPage extends StatefulWidget {
  final PromotionFeedFormMode mode;
  final String? id;

  const PromotionFeedFormPage({
    super.key,
    this.mode = PromotionFeedFormMode.create,
    this.id,
  });

  @override
  State<PromotionFeedFormPage> createState() => _PromotionFeedFormPageState();
}

class _PromotionFeedFormPageState extends State<PromotionFeedFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _updateTypeController = TextEditingController();
  final _targetSegmentController = TextEditingController();
  bool _sendInAppValue = false;
  bool _sendWhatsappValue = false;
  bool _sendSmsValue = false;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _updateTypeController.dispose();
    _targetSegmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCreate = widget.mode == PromotionFeedFormMode.create;

    return Scaffold(
      appBar: AppBar(
        title: Text(isCreate ? 'New Promotions' : 'Edit Promotions'),
      ),
      body: BlocListener<PromotionFeedBloc, PromotionFeedState>(
        listener: (context, state) {
          if (state is PromotionFeedOperationSuccess) {
            setState(() => _isSubmitting = false);
            Navigator.of(context).pop(true);
          }
          if (state is PromotionFeedFailure) {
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
                  controller: _updateTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Update Type',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _targetSegmentController,
                  decoration: const InputDecoration(
                    labelText: 'Target Segment',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Send In App'),
                  value: _sendInAppValue,
                  onChanged: (v) => setState(() => _sendInAppValue = v),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Send Whatsapp'),
                  value: _sendWhatsappValue,
                  onChanged: (v) => setState(() => _sendWhatsappValue = v),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Send Sms'),
                  value: _sendSmsValue,
                  onChanged: (v) => setState(() => _sendSmsValue = v),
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
                      : Text(isCreate ? 'Create Promotions' : 'Save Changes'),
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

    context.read<PromotionFeedBloc>().add(
      PromotionFeedCreateRequested(
        CreatePromotionFeedParams(
        title: _titleController.text,
        body: _bodyController.text,
        updateType: _updateTypeController.text,
        targetSegment: _targetSegmentController.text,
        sendInApp: _sendInAppValue,
        sendWhatsapp: _sendWhatsappValue,
        sendSms: _sendSmsValue,
        ),
      ),
    );
  }
}
