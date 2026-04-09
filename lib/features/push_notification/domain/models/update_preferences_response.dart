class UpdatePreferencesResponse {
  final bool updated;

  const UpdatePreferencesResponse({
    required this.updated,
  });

  factory UpdatePreferencesResponse.fromJson(Map<String, dynamic> json) {
    return UpdatePreferencesResponse(
      updated: json['updated'] as bool,
    );
  }
}
