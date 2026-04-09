class StartTrackingRequest {
  final int intervalSeconds;

  const StartTrackingRequest({
    required this.intervalSeconds,
  });

  Map<String, dynamic> toJson() => {
      'interval_seconds': intervalSeconds,
  };
}
