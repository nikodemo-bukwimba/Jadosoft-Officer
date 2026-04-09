class StopTrackingRequest {
  final String trackingId;

  const StopTrackingRequest({
    required this.trackingId,
  });

  Map<String, dynamic> toJson() => {
      'tracking_id': trackingId,
  };
}
