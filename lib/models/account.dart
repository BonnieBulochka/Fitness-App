/// Versions of the legal documents. Bump a version to require re-acceptance.
const termsVersion = '2026-11-01';
const privacyVersion = '2026-11-01';

/// Records exactly what the user agreed to and when (GDPR Art. 7(1): the
/// controller must be able to demonstrate consent).
class ConsentRecord {
  final String termsVersion;
  final String privacyVersion;
  final DateTime acceptedAt;

  /// Explicit consent to process health data (GDPR Art. 9(2)(a)). Required for
  /// check-ins and tracking.
  final bool healthData;

  /// Optional: sending photos and data to the AI provider for coaching.
  final bool aiProcessing;

  /// Optional: marketing emails.
  final bool marketing;

  const ConsentRecord({
    required this.termsVersion,
    required this.privacyVersion,
    required this.acceptedAt,
    required this.healthData,
    this.aiProcessing = false,
    this.marketing = false,
  });

  ConsentRecord copyWith({bool? aiProcessing, bool? marketing}) => ConsentRecord(
    termsVersion: termsVersion,
    privacyVersion: privacyVersion,
    acceptedAt: acceptedAt,
    healthData: healthData,
    aiProcessing: aiProcessing ?? this.aiProcessing,
    marketing: marketing ?? this.marketing,
  );

  Map<String, dynamic> toJson() => {
    'termsVersion': termsVersion,
    'privacyVersion': privacyVersion,
    'acceptedAt': acceptedAt.toIso8601String(),
    'healthData': healthData,
    'aiProcessing': aiProcessing,
    'marketing': marketing,
  };

  factory ConsentRecord.fromJson(Map<String, dynamic> j) => ConsentRecord(
    termsVersion: j['termsVersion'] as String,
    privacyVersion: j['privacyVersion'] as String,
    acceptedAt: DateTime.parse(j['acceptedAt'] as String),
    healthData: j['healthData'] as bool,
    aiProcessing: j['aiProcessing'] as bool? ?? false,
    marketing: j['marketing'] as bool? ?? false,
  );
}

class Account {
  /// Null while using the app as a guest.
  final String? email;
  final String? displayName;
  final ConsentRecord? consent;
  final bool premium;

  const Account({this.email, this.displayName, this.consent, this.premium = false});

  static const guest = Account();

  bool get isRegistered => email != null;

  /// Check-ins and tracking need registration plus current terms accepted.
  bool get canTrack =>
      isRegistered &&
      consent != null &&
      consent!.healthData &&
      consent!.termsVersion == termsVersion &&
      consent!.privacyVersion == privacyVersion;

  Map<String, dynamic> toJson() => {
    'email': email,
    'displayName': displayName,
    'consent': consent?.toJson(),
    'premium': premium,
  };

  factory Account.fromJson(Map<String, dynamic> j) => Account(
    email: j['email'] as String?,
    displayName: j['displayName'] as String?,
    consent: j['consent'] == null
        ? null
        : ConsentRecord.fromJson(Map<String, dynamic>.from(j['consent'] as Map)),
    premium: j['premium'] as bool? ?? false,
  );
}
