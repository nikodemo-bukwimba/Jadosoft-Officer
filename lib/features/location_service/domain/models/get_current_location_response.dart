class GetCurrentLocationResponse {
  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime timestamp;

  const GetCurrentLocationResponse({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
  });

  factory GetCurrentLocationResponse.fromJson(Map<String, dynamic> json) {
    return GetCurrentLocationResponse(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      accuracy: (json['accuracy'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
