/// Versions of the legal documents. Bump a version to require re-acceptance.
const termsVersion = '2026-12-07';
const privacyVersion = '2026-12-07';

const currentTermsVersion = termsVersion;
const currentPrivacyVersion = privacyVersion;

/// What a consent event is about.
enum ConsentPurpose {
  terms('Terms and Conditions', true),
  privacy('Privacy Policy', true),
  healthData('Processing of personal and health data', true),
  photos('Storage and processing of progress photos', true),
  healthConnection('Reading Apple Health / Health Connect (steps, watch workouts)', false),
  aiProcessing('Sharing data and photos with the AI provider', false),
  marketing('Marketing emails', false);

  const ConsentPurpose(this.label, this.mandatory);
  final String label;
  final bool mandatory;
}

/// One append-only line of the consent log: who agreed (or withdrew) to
/// what, which document version, when and where in the app.
class ConsentLogEntry {
  final String id;
  final DateTime at;
  final ConsentPurpose purpose;
  final bool granted;
  final String version;
  final String source;
  final String? subject;

  const ConsentLogEntry({
    required this.id,
    required this.at,
    required this.purpose,
    required this.granted,
    required this.version,
    required this.source,
    this.subject,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'at': at.toIso8601String(),
    'purpose': purpose.name,
    'granted': granted,
    'version': version,
    'source': source,
    'subject': subject,
  };

  factory ConsentLogEntry.fromJson(Map<String, dynamic> j) => ConsentLogEntry(
    id: j['id'] as String,
    at: DateTime.parse(j['at'] as String),
    purpose: ConsentPurpose.values.byName(j['purpose'] as String),
    granted: j['granted'] as bool,
    version: j['version'] as String,
    source: j['source'] as String,
    subject: j['subject'] as String?,
  );
}

/// Records exactly what the user agreed to and when (GDPR Art. 7(1): the
/// controller must be able to demonstrate consent).
class ConsentRecord {
  final String termsVersion;
  final String privacyVersion;
  final DateTime acceptedAt;

  /// Explicit consent to process health data (GDPR Art. 9(2)(a)). Required for
  /// check-ins and tracking.
  final bool healthData;

  /// Explicit consent to store and process body / progress photos. Required.
  final bool photos;

  /// Optional: reading steps and watch workouts from Apple Health /
  /// Health Connect. Can be withdrawn any time in Settings → Privacy.
  final bool healthConnection;

  /// Optional: sending photos and data to the AI provider for coaching.
  final bool aiProcessing;

  /// Optional: marketing emails.
  final bool marketing;

  const ConsentRecord({
    required this.termsVersion,
    required this.privacyVersion,
    required this.acceptedAt,
    required this.healthData,
    this.photos = false,
    this.healthConnection = false,
    this.aiProcessing = false,
    this.marketing = false,
  });

  /// The current Terms and Privacy Policy were accepted.
  bool get termsCurrent => termsVersion == currentTermsVersion && privacyVersion == currentPrivacyVersion;

  /// Enough to log food, workouts and activity (guests included).
  bool get dataOk => termsCurrent && healthData;

  /// Everything that is mandatory for an account (check-ins with photos)
  /// is granted for the current document versions.
  bool get isCurrent => dataOk && photos;

  bool granted(ConsentPurpose p) => switch (p) {
    ConsentPurpose.terms || ConsentPurpose.privacy => true,
    ConsentPurpose.healthData => healthData,
    ConsentPurpose.photos => photos,
    ConsentPurpose.healthConnection => healthConnection,
    ConsentPurpose.aiProcessing => aiProcessing,
    ConsentPurpose.marketing => marketing,
  };

  ConsentRecord copyWith({bool? healthData, bool? healthConnection, bool? aiProcessing, bool? marketing}) =>
      ConsentRecord(
        termsVersion: termsVersion,
        privacyVersion: privacyVersion,
        acceptedAt: acceptedAt,
        healthData: healthData ?? this.healthData,
        photos: photos,
        healthConnection: healthConnection ?? this.healthConnection,
        aiProcessing: aiProcessing ?? this.aiProcessing,
        marketing: marketing ?? this.marketing,
      );

  Map<String, dynamic> toJson() => {
    'termsVersion': termsVersion,
    'privacyVersion': privacyVersion,
    'acceptedAt': acceptedAt.toIso8601String(),
    'healthData': healthData,
    'photos': photos,
    'healthConnection': healthConnection,
    'aiProcessing': aiProcessing,
    'marketing': marketing,
  };

  factory ConsentRecord.fromJson(Map<String, dynamic> j) => ConsentRecord(
    termsVersion: j['termsVersion'] as String,
    privacyVersion: j['privacyVersion'] as String,
    acceptedAt: DateTime.parse(j['acceptedAt'] as String),
    healthData: j['healthData'] as bool,
    // Records from before the photo consent existed must be re-collected.
    photos: j['photos'] as bool? ?? false,
    healthConnection: j['healthConnection'] as bool? ?? false,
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

  /// Check-ins, reports and the AI features need a free account plus every
  /// mandatory consent (photos included).
  bool get canTrack => isRegistered && (consent?.isCurrent ?? false);

  /// The current Terms and Privacy Policy were accepted (asked on first launch,
  /// guests included).
  bool get hasTermsAccepted => consent?.termsCurrent ?? false;

  /// Everything asked on first launch: the current Terms and Privacy Policy
  /// and the consent to process personal and health data, photos included.
  /// The app can't be used without it.
  bool get hasMandatoryConsents => consent?.isCurrent ?? false;

  /// Consent to process personal and health data is in place, so food,
  /// workouts and activity can be logged (guests can give it too, the first
  /// time they enter personal data).
  bool get hasDataConsent => consent?.dataOk ?? false;

  /// Photos may be stored (profile picture, check-ins, meal scans).
  bool get hasPhotoConsent => (consent?.termsCurrent ?? false) && consent!.photos;

  Map<String, dynamic> toJson() => {
    'email': email,
    'displayName': displayName,
    'consent': consent?.toJson(),
    'premium': premium,
  };

  factory Account.fromJson(Map<String, dynamic> j) => Account(
    email: j['email'] as String?,
    displayName: j['displayName'] as String?,
    consent: j['consent'] == null ? null : ConsentRecord.fromJson(Map<String, dynamic>.from(j['consent'] as Map)),
    premium: j['premium'] as bool? ?? false,
  );
}
