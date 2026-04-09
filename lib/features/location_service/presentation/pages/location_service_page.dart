import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/location_service_cubit.dart';
import '../cubit/location_service_state.dart';
import '../widgets/location_service_operation_card.dart';
import '../widgets/location_service_sync_status.dart';

class LocationServicePage extends StatelessWidget {
  const LocationServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS Tracking'),
      ),
      body: BlocBuilder<LocationServiceCubit, LocationServiceState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              LocationServiceSyncStatus(
                lastSyncAt: state.lastSyncAt,
                isLoading: state.isLoading,
              ),
              const SizedBox(height: 16),
              Text('Operations', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              LocationServiceOperationCard(
                title: 'Get Current Location',
                subtitle: 'GET /location',
                icon: Icons.gps_fixed,
                isLoading: state.isGetCurrentLocationLoading,
                error: state.getCurrentLocationError,
              onExecute: () => context.read<LocationServiceCubit>().getCurrentLocation(),
              ),
              const SizedBox(height: 8),
              LocationServiceOperationCard(
                title: 'Start Tracking',
                subtitle: 'POST /tracking/start',
                icon: Icons.play_arrow,
                isLoading: state.isStartTrackingLoading,
                error: state.startTrackingError,
              // Requires parameters -- wire up from your UI
              ),
              const SizedBox(height: 8),
              LocationServiceOperationCard(
                title: 'Stop Tracking',
                subtitle: 'POST /tracking/stop',
                icon: Icons.stop,
                isLoading: state.isStopTrackingLoading,
                error: state.stopTrackingError,
              // Requires parameters -- wire up from your UI
              ),
              const SizedBox(height: 8),

              ],
            ),
          );
        },
      ),
    );
  }
}
