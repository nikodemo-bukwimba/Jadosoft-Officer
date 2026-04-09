class StartTrackingResponse {
  final String trackingId;
  final bool started;

  const StartTrackingResponse({
    required this.trackingId,
    required this.started,
  });

  factory StartTrackingResponse.fromJson(Map<String, dynamic> json) {
    return StartTrackingResponse(
      trackingId: json['tracking_id'] as String,
      started: json['started'] as bool,
    );
  }
}
