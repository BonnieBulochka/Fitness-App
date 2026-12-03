// Online coaching marketplace: personal trainers publish a coach page that
// clients can browse, filter and send a coaching request to.

const trainerSpecialties = [
  'Fat loss',
  'Glutes & legs',
  'Bikini / competition prep',
  'Strength',
  'Muscle gain',
  'Nutrition',
  'Postnatal',
  'Posture & mobility',
  'Beginners',
  'Over 40',
];

const trainerLanguages = ['English', 'Russian', 'Italian', 'Spanish', 'German', 'French'];

const trainerFormats = ['Online programme', 'Weekly check-ins', 'Video calls', 'Chat support', 'In person'];

class Certification {
  final String name;
  final String issuer;
  final int year;

  /// Set by the platform after checking the certificate, never by the coach.
  final bool verified;

  const Certification({required this.name, required this.issuer, required this.year, this.verified = false});

  Map<String, dynamic> toJson() => {'name': name, 'issuer': issuer, 'year': year, 'verified': verified};

  factory Certification.fromJson(Map<String, dynamic> j) => Certification(
    name: j['name'] as String,
    issuer: j['issuer'] as String? ?? '',
    year: j['year'] as int? ?? 0,
    verified: j['verified'] as bool? ?? false,
  );
}

class TrainerPost {
  final String id;
  final DateTime at;
  final String text;

  const TrainerPost({required this.id, required this.at, required this.text});

  Map<String, dynamic> toJson() => {'id': id, 'at': at.toIso8601String(), 'text': text};

  factory TrainerPost.fromJson(Map<String, dynamic> j) =>
      TrainerPost(id: j['id'] as String, at: DateTime.parse(j['at'] as String), text: j['text'] as String);
}

class TrainerProfile {
  final String id;
  final String name;
  final String headline;
  final String bio;
  final String location;
  final String gender; // 'female', 'male', 'other'
  final int yearsExperience;
  final int pricePerMonth; // EUR
  final List<String> specialties;
  final List<String> languages;
  final List<String> formats;
  final List<Certification> certifications;
  final List<String> results;
  final List<TrainerPost> posts;
  final bool acceptingClients;
  final double rating;
  final int reviews;
  final int clientsCoached;

  /// The signed-in user's own coach page.
  final bool mine;

  const TrainerProfile({
    required this.id,
    required this.name,
    required this.headline,
    required this.bio,
    this.location = '',
    this.gender = 'female',
    this.yearsExperience = 0,
    this.pricePerMonth = 0,
    this.specialties = const [],
    this.languages = const [],
    this.formats = const [],
    this.certifications = const [],
    this.results = const [],
    this.posts = const [],
    this.acceptingClients = true,
    this.rating = 0,
    this.reviews = 0,
    this.clientsCoached = 0,
    this.mine = false,
  });

  bool get verified => certifications.any((c) => c.verified);

  String get initials => name.trim().split(RegExp(r'\s+')).take(2).map((w) => w[0].toUpperCase()).join();

  TrainerProfile copyWith({List<TrainerPost>? posts}) => TrainerProfile(
    id: id,
    name: name,
    headline: headline,
    bio: bio,
    location: location,
    gender: gender,
    yearsExperience: yearsExperience,
    pricePerMonth: pricePerMonth,
    specialties: specialties,
    languages: languages,
    formats: formats,
    certifications: certifications,
    results: results,
    posts: posts ?? this.posts,
    acceptingClients: acceptingClients,
    rating: rating,
    reviews: reviews,
    clientsCoached: clientsCoached,
    mine: mine,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'headline': headline,
    'bio': bio,
    'location': location,
    'gender': gender,
    'yearsExperience': yearsExperience,
    'pricePerMonth': pricePerMonth,
    'specialties': specialties,
    'languages': languages,
    'formats': formats,
    'certifications': certifications.map((c) => c.toJson()).toList(),
    'results': results,
    'posts': posts.map((p) => p.toJson()).toList(),
    'acceptingClients': acceptingClients,
    'rating': rating,
    'reviews': reviews,
    'clientsCoached': clientsCoached,
    'mine': mine,
  };

  static List<String> _strings(Object? v) => (v as List? ?? const []).cast<String>();

  factory TrainerProfile.fromJson(Map<String, dynamic> j) => TrainerProfile(
    id: j['id'] as String,
    name: j['name'] as String,
    headline: j['headline'] as String? ?? '',
    bio: j['bio'] as String? ?? '',
    location: j['location'] as String? ?? '',
    gender: j['gender'] as String? ?? 'female',
    yearsExperience: j['yearsExperience'] as int? ?? 0,
    pricePerMonth: j['pricePerMonth'] as int? ?? 0,
    specialties: _strings(j['specialties']),
    languages: _strings(j['languages']),
    formats: _strings(j['formats']),
    certifications: (j['certifications'] as List? ?? const [])
        .map((e) => Certification.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    results: _strings(j['results']),
    posts: (j['posts'] as List? ?? const [])
        .map((e) => TrainerPost.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    acceptingClients: j['acceptingClients'] as bool? ?? true,
    rating: (j['rating'] as num?)?.toDouble() ?? 0,
    reviews: j['reviews'] as int? ?? 0,
    clientsCoached: j['clientsCoached'] as int? ?? 0,
    mine: j['mine'] as bool? ?? false,
  );
}

/// A client's request to start coaching with a trainer.
class CoachingRequest {
  final String id;
  final String trainerId;
  final DateTime at;
  final String goal;
  final String message;

  const CoachingRequest({
    required this.id,
    required this.trainerId,
    required this.at,
    required this.goal,
    required this.message,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'trainerId': trainerId,
    'at': at.toIso8601String(),
    'goal': goal,
    'message': message,
  };

  factory CoachingRequest.fromJson(Map<String, dynamic> j) => CoachingRequest(
    id: j['id'] as String,
    trainerId: j['trainerId'] as String,
    at: DateTime.parse(j['at'] as String),
    goal: j['goal'] as String? ?? '',
    message: j['message'] as String? ?? '',
  );
}
