class RegisterTokenResponse {
  final String deviceId;
  final bool registered;

  const RegisterTokenResponse({
    required this.deviceId,
    required this.registered,
  });

  factory RegisterTokenResponse.fromJson(Map<String, dynamic> json) {
    return RegisterTokenResponse(
      deviceId: json['device_id'] as String,
      registered: json['registered'] as bool,
    );
  }
}
