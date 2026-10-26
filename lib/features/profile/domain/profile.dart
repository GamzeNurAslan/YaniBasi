class Profile {
  const Profile({
    required this.id,
    this.displayName,
    this.healthDataConsentAt,
    this.consentVersion,
  });

  final String id;
  final String? displayName;
  final DateTime? healthDataConsentAt;
  final String? consentVersion;

  bool hasConsentFor(String version) =>
      healthDataConsentAt != null && consentVersion == version;

  factory Profile.fromJson(Map<String, dynamic> json) {
    final consentAt = json['health_data_consent_at'] as String?;
    return Profile(
      id: json['id'] as String,
      displayName: json['display_name'] as String?,
      healthDataConsentAt: consentAt == null
          ? null
          : DateTime.parse(consentAt).toLocal(),
      consentVersion: json['consent_version'] as String?,
    );
  }
}
