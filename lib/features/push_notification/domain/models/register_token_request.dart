class RegisterTokenRequest {
  final String fcmToken;
  final String platform;

  const RegisterTokenRequest({
    required this.fcmToken,
    required this.platform,
  });

  Map<String, dynamic> toJson() => {
      'fcm_token': fcmToken,
      'platform': platform,
  };
}
