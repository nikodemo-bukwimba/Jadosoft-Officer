import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/officer_dashboard_cubit.dart';
import '../cubit/officer_dashboard_state.dart';
import '../widgets/officer_dashboard_metric_card.dart';

class OfficerDashboardDashboardPage extends StatelessWidget {
  const OfficerDashboardDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => context.read<OfficerDashboardCubit>().refresh(),
          ),
        ],
      ),
      body: BlocBuilder<OfficerDashboardCubit, OfficerDashboardState>(
        builder: (context, state) {
          if (state is OfficerDashboardLoading || state is OfficerDashboardInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is OfficerDashboardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48,
                      color: Theme.of(context).colorScheme.error),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () =>
                        context.read<OfficerDashboardCubit>().refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is OfficerDashboardLoaded) {
            final projection = state.projection;
            return RefreshIndicator(
              onRefresh: () =>
                  context.read<OfficerDashboardCubit>().refresh(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        OfficerDashboardMetricCard(
                          title: 'Visits Today',
                          value: projection.visitsToday.toString(),
                          icon: Icons.place,
                          color: Colors.blue,
                        ),
                        OfficerDashboardMetricCard(
                          title: 'This Week',
                          value: projection.visitsThisWeek.toString(),
                          icon: Icons.date_range,
                          color: Colors.green,
                        ),
                        OfficerDashboardMetricCard(
                          title: 'My Customers',
                          value: projection.totalCustomers.toString(),
                          icon: Icons.store,
                          color: Colors.orange,
                        ),
                        OfficerDashboardMetricCard(
                          title: 'Plans Pending',
                          value: projection.pendingPlan.toString(),
                          icon: Icons.calendar_month,
                          color: Colors.purple,
                        ),
                        OfficerDashboardMetricCard(
                          title: "Today's Report",
                          value: '${projection.reportStatus.length} items',
                          icon: Icons.summarize,
                          color: Colors.red,
                        ),
                        OfficerDashboardMetricCard(
                          title: 'Recent Visits',
                          value: '${projection.recentVisits.length} items',
                          icon: Icons.bar_chart,
                          color: Colors.teal,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    Text(
                      "Today's Report",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    ...projection.reportStatus.map(
                      (item) => Card(
                        child: ListTile(
                          title: Text(item.id),
                          dense: true,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        'Updated: ${projection.generatedAt.toIso8601String().split('T').first}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant,
                            ),
                      ),
                    ),
                  ],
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