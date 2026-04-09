class GetPreferencesResponse {
  final bool planApprovals;
  final bool reportFeedback;
  final bool productUpdates;
  final bool systemAlerts;

  const GetPreferencesResponse({
    required this.planApprovals,
    required this.reportFeedback,
    required this.productUpdates,
    required this.systemAlerts,
  });

  factory GetPreferencesResponse.fromJson(Map<String, dynamic> json) {
    return GetPreferencesResponse(
      planApprovals: json['plan_approvals'] as bool,
      reportFeedback: json['report_feedback'] as bool,
      productUpdates: json['product_updates'] as bool,
      systemAlerts: json['system_alerts'] as bool,
    );
  }
}
