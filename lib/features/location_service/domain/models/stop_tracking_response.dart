class StopTrackingResponse {
  final bool stopped;
  final int pointsRecorded;

  const StopTrackingResponse({
    required this.stopped,
    required this.pointsRecorded,
  });

  factory StopTrackingResponse.fromJson(Map<String, dynamic> json) {
    return StopTrackingResponse(
      stopped: json['stopped'] as bool,
      pointsRecorded: json['points_recorded'] as int,
    );
  }
}
