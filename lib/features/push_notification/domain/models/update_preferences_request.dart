class UpdatePreferencesRequest {
  final bool? planApprovals;
  final bool? reportFeedback;
  final bool? productUpdates;
  final bool? systemAlerts;

  const UpdatePreferencesRequest({
    this.planApprovals,
    this.reportFeedback,
    this.productUpdates,
    this.systemAlerts,
  });

  Map<String, dynamic> toJson() => {
      'plan_approvals': planApprovals,
      'report_feedback': reportFeedback,
      'product_updates': productUpdates,
      'system_alerts': systemAlerts,
  };
}
