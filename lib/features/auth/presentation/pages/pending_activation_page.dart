// pending_activation_page.dart
// ─────────────────────────────────────────────────────────────
// Shown when authenticated but no org role assigned yet.
//
// Loading state is LOCAL (_accepting flag in StatefulWidget) — the
// page never depends on AuthLoading, which would freeze the UI on
// any server error during invitation acceptance.
//
// BlocListener reacts only to:
//   AuthInvitationAccepted  → green snackbar, router navigates away
//   AuthInvitationFailed    → red inline error, re-enables button
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class PendingActivationPage extends StatelessWidget {
  const PendingActivationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PendingActivationView();
  }
}

class _PendingActivationView extends StatefulWidget {
  const _PendingActivationView();

  @override
  State<_PendingActivationView> createState() => _PendingActivationViewState();
}

class _PendingActivationViewState extends State<_PendingActivationView> {
  // Local flag — avoids depending on AuthLoading for the invitation flow.
  bool _accepting = false;

  void _setAccepting(bool value) {
    if (mounted) setState(() => _accepting = value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocListener<AuthBloc, AuthState>(
      // Only listen to invitation-specific states — ignore all others
      // (AuthLoading, AuthAuthenticated etc.) so this listener never
      // fires on unrelated auth operations.
      listenWhen: (_, current) =>
          current is AuthInvitationAccepted || current is AuthInvitationFailed,
      listener: (context, state) {
        _setAccepting(false); // always stop spinner first

        if (state is AuthInvitationAccepted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  'You have joined ${state.orgName} successfully!',
                ),
                backgroundColor: Colors.green.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          // Router navigates away automatically when AuthAuthenticated fires.
        }

        if (state is AuthInvitationFailed) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ── Icon / spinner ────────────────────────────
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: _accepting
                          ? Padding(
                              padding: const EdgeInsets.all(20),
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: scheme.onSecondaryContainer,
                              ),
                            )
                          : Icon(
                              Icons.hourglass_top_rounded,
                              size: 40,
                              color: scheme.onSecondaryContainer,
                            ),
                    ),
                    const SizedBox(height: 32),

                    // ── Headline ──────────────────────────────────
                    Text(
                      'Account Pending Activation',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your account has been created but has not been '
                      'assigned a role yet.\n\n'
                      'Ask your administrator to invite you, or enter '
                      'an invitation token if you already received one.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                    ),
                    const SizedBox(height: 28),

                    // ── Enter invitation token ─────────────────────
                    FilledButton.icon(
                      onPressed:
                          _accepting ? null : () => _showAcceptDialog(context),
                      icon: const Icon(Icons.vpn_key_outlined, size: 18),
                      label: const Text('Enter Invitation Token'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Check again ───────────────────────────────
                    OutlinedButton.icon(
                      onPressed: _accepting
                          ? null
                          : () => context
                              .read<AuthBloc>()
                              .add(AuthSessionRefreshRequested()),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Check Again'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Sign out ──────────────────────────────────
                    TextButton.icon(
                      onPressed: _accepting
                          ? null
                          : () => context
                              .read<AuthBloc>()
                              .add(AuthLogoutRequested()),
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text('Sign Out'),
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAcceptDialog(BuildContext context) {
    final authBloc = context.read<AuthBloc>();

    showDialog<String?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _AcceptInvitationDialog(),
    ).then((token) {
      // Dialog returns the token string on confirm, null on cancel.
      if (token == null || token.isEmpty) return;
      _setAccepting(true);
      authBloc.add(AuthInvitationAcceptRequested(token));
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pure UI dialog — returns the trimmed token string via Navigator.pop(token),
// or null if cancelled. No bloc calls inside the dialog itself.
// ─────────────────────────────────────────────────────────────────────────────
class _AcceptInvitationDialog extends StatefulWidget {
  const _AcceptInvitationDialog();

  @override
  State<_AcceptInvitationDialog> createState() =>
      _AcceptInvitationDialogState();
}

class _AcceptInvitationDialogState extends State<_AcceptInvitationDialog> {
  final _tokenCtrl = TextEditingController();
  String? _validationError;

  @override
  void dispose() {
    _tokenCtrl.dispose();
    super.dispose();
  }

  void _confirm() {
    final token = _tokenCtrl.text.trim();
    if (token.isEmpty) {
      setState(() => _validationError = 'Please enter an invitation token.');
      return;
    }
    Navigator.of(context).pop(token); // return token to caller
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.group_add_outlined),
          SizedBox(width: 10),
          Text('Accept Invitation'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Info banner ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Colors.blue.shade700,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Enter the invitation token from your email to '
                    'join an organization.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Token field ───────────────────────────────────────
          TextField(
            controller: _tokenCtrl,
            decoration: InputDecoration(
              labelText: 'Invitation Token *',
              hintText: 'Paste your token here',
              prefixIcon: const Icon(Icons.vpn_key_outlined),
              border: const OutlineInputBorder(),
              errorText: _validationError,
            ),
            maxLines: 2,
            minLines: 1,
            onChanged: (_) {
              if (_validationError != null) {
                setState(() => _validationError = null);
              }
            },
            onSubmitted: (_) => _confirm(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null), // cancel
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _confirm,
          icon: const Icon(Icons.check),
          label: const Text('Accept'),
        ),
      ],
    );
  }
}
