import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/push_notification_cubit.dart';
import '../cubit/push_notification_state.dart';
import '../widgets/push_notification_operation_card.dart';
import '../widgets/push_notification_sync_status.dart';

class PushNotificationPage extends StatelessWidget {
  const PushNotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Push Notifications'),
      ),
      body: BlocBuilder<PushNotificationCubit, PushNotificationState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              PushNotificationSyncStatus(
                lastSyncAt: state.lastSyncAt,
                isLoading: state.isLoading,
              ),
              const SizedBox(height: 16),
              Text('Operations', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              PushNotificationOperationCard(
                title: 'Register Device',
                subtitle: 'POST /devices',
                icon: Icons.phone_android,
                isLoading: state.isRegisterTokenLoading,
                error: state.registerTokenError,
              // Requires parameters -- wire up from your UI
              ),
              const SizedBox(height: 8),
              PushNotificationOperationCard(
                title: 'Notification Preferences',
                subtitle: 'GET /preferences',
                icon: Icons.settings,
                isLoading: state.isGetPreferencesLoading,
                error: state.getPreferencesError,
              onExecute: () => context.read<PushNotificationCubit>().getPreferences(),
              ),
              const SizedBox(height: 8),
              PushNotificationOperationCard(
                title: 'Update Preferences',
                subtitle: 'PATCH /preferences',
                icon: Icons.tune,
                isLoading: state.isUpdatePreferencesLoading,
                error: state.updatePreferencesError,
              // Requires parameters -- wire up from your UI
              ),
              const SizedBox(height: 8),

              const SizedBox(height: 24),
              Text('Webhooks', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.webhook, size: 20),
                      title: Text('Notification Received'),
                      subtitle: Text('Event: notification.received'),
                      dense: true,
                    ),
                  ],
                ),
              ),
              ],
            ),
          );
        },
      ),
    );
  }
}
