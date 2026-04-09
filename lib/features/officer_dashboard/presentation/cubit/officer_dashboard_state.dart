import 'package:equatable/equatable.dart';
import '../../domain/projections/officer_dashboard_projection.dart';

abstract class OfficerDashboardState extends Equatable {
  const OfficerDashboardState();
  @override
  List<Object?> get props => [];
}

class OfficerDashboardInitial extends OfficerDashboardState {}

class OfficerDashboardLoading extends OfficerDashboardState {}

class OfficerDashboardLoaded extends OfficerDashboardState {
  final OfficerDashboardProjection projection;
  const OfficerDashboardLoaded(this.projection);

  @override
  List<Object?> get props => [projection];
}

class OfficerDashboardError extends OfficerDashboardState {
  final String message;
  const OfficerDashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
