  import '../../../../core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/notification_inbox_bloc.dart';
import '../bloc/notification_inbox_event.dart';
import '../bloc/notification_inbox_state.dart';
import '../widgets/notification_inbox_card.dart';

class NotificationInboxListPage extends StatefulWidget {
  const NotificationInboxListPage({super.key});

  @override
  State<NotificationInboxListPage> createState() => _NotificationInboxListPageState();
}

class _NotificationInboxListPageState extends State<NotificationInboxListPage> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationInboxBloc>().add(NotificationInboxLoadAllRequested());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Notificationss')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .pushNamed('/notification_inboxs/create')
            .then((_) => context.read<NotificationInboxBloc>().add(NotificationInboxLoadAllRequested())),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<NotificationInboxBloc, NotificationInboxState>(
        listener: (context, state) {
          if (state is NotificationInboxOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<NotificationInboxBloc>().add(NotificationInboxLoadAllRequested());
          }
          if (state is NotificationInboxFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is NotificationInboxLoading || state is NotificationInboxInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is NotificationInboxEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: scheme.outlineVariant),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is NotificationInboxFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.read<NotificationInboxBloc>().add(NotificationInboxLoadAllRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is NotificationInboxListLoaded) {
            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<NotificationInboxBloc>().add(NotificationInboxLoadAllRequested()),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.items.length,
                itemBuilder: (_, i) => NotificationInboxCard(
                  item: state.items[i],
                  onTap: () => Navigator.of(context)
                      .pushNamed('/notification_inboxs/detail', arguments: {'id': state.items[i].id})
                      .then((_) => context.read<NotificationInboxBloc>().add(NotificationInboxLoadAllRequested())),
                  onDelete: () => context.read<NotificationInboxBloc>()
                      .add(NotificationInboxDeleteRequested(state.items[i].id)),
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
