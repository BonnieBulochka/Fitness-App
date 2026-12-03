import '../models/trainer.dart';

/// Sample coach pages so the marketplace is not empty in the prototype.
/// Production: loaded from the backend; only approved coaches are listed.
final sampleTrainers = <TrainerProfile>[
  TrainerProfile(
    id: 'tr_giulia',
    name: 'Giulia Moretti',
    headline: 'Glute & bikini coach – stage-ready, sustainably',
    bio:
        'IFBB bikini athlete and coach. I build programmes around your schedule and your gym, with weekly '
        'check-ins, macro adjustments and posing practice for competitors. No crash diets.',
    location: 'Milan, Italy',
    yearsExperience: 9,
    pricePerMonth: 129,
    specialties: ['Glutes & legs', 'Bikini / competition prep', 'Fat loss', 'Nutrition'],
    languages: ['Italian', 'English'],
    formats: ['Online programme', 'Weekly check-ins', 'Video calls'],
    certifications: [
      Certification(name: 'Personal Trainer Level 3', issuer: 'ISSA', year: 2016, verified: true),
      Certification(name: 'Sports Nutrition', issuer: 'Precision Nutrition L1', year: 2018, verified: true),
    ],
    results: ['Over 60 clients on stage, 14 overall winners', 'Average −6 cm waist in 12 weeks (off-season clients)'],
    posts: [
      TrainerPost(
        id: 'p1',
        at: DateTime.utc(2026, 11, 28),
        text: 'Two spots left for January prep. Show day is 9 months away – the best time to start is now.',
      ),
      TrainerPost(
        id: 'p2',
        at: DateTime.utc(2026, 11, 20),
        text: 'Hip thrust tip: pause 1 s at the top and keep the chin tucked. Your glutes will thank you.',
      ),
    ],
    rating: 4.9,
    reviews: 87,
    clientsCoached: 240,
  ),
  TrainerProfile(
    id: 'tr_anna',
    name: 'Anna Volkova',
    headline: 'Fat loss without starving – for busy women',
    bio:
        'Nutritionist and strength coach. I help women lose fat while keeping their energy: simple meal '
        'structures, 3 workouts a week and habits that last after coaching ends.',
    location: 'Online · CET',
    yearsExperience: 6,
    pricePerMonth: 79,
    specialties: ['Fat loss', 'Nutrition', 'Beginners', 'Over 40'],
    languages: ['Russian', 'English'],
    formats: ['Online programme', 'Weekly check-ins', 'Chat support'],
    certifications: [
      Certification(name: 'Certified Personal Trainer', issuer: 'NASM', year: 2019, verified: true),
      Certification(name: 'Nutrition Coach', issuer: 'NASM-CNC', year: 2020, verified: true),
    ],
    results: ['300+ women coached', 'Most clients lose 4–8 kg in the first 12 weeks'],
    posts: [
      TrainerPost(
        id: 'p1',
        at: DateTime.utc(2026, 11, 30),
        text: 'Protein at breakfast is my #1 tip for evening cravings. Aim for 25–30 g.',
      ),
    ],
    rating: 4.8,
    reviews: 142,
    clientsCoached: 310,
  ),
  TrainerProfile(
    id: 'tr_marco',
    name: 'Marco Rossi',
    headline: 'Strength first – lift heavy, move well',
    bio:
        'Powerlifting coach. Technique reviews from your videos every week, periodised programmes and '
        'honest feedback. Great for women who want to get properly strong.',
    location: 'Rome, Italy',
    gender: 'male',
    yearsExperience: 12,
    pricePerMonth: 99,
    specialties: ['Strength', 'Muscle gain', 'Posture & mobility'],
    languages: ['Italian', 'English', 'Spanish'],
    formats: ['Online programme', 'Video calls', 'In person'],
    certifications: [Certification(name: 'CSCS', issuer: 'NSCA', year: 2013, verified: true)],
    results: ['Clients average +25 kg on their deadlift in 16 weeks'],
    rating: 4.7,
    reviews: 64,
    clientsCoached: 180,
  ),
  TrainerProfile(
    id: 'tr_sofia',
    name: 'Sofía Herrera',
    headline: 'Postnatal & core recovery coach',
    bio:
        'Women\'s health coach specialised in the return to training after pregnancy: diastasis-safe core '
        'work, pelvic-floor-friendly progressions and realistic plans for new mums.',
    location: 'Barcelona, Spain',
    yearsExperience: 8,
    pricePerMonth: 89,
    specialties: ['Postnatal', 'Posture & mobility', 'Beginners'],
    languages: ['Spanish', 'English'],
    formats: ['Online programme', 'Video calls', 'Chat support'],
    certifications: [
      Certification(name: 'Pre & Postnatal Coaching', issuer: 'GGS', year: 2019, verified: true),
      Certification(name: 'Personal Trainer', issuer: 'ACE', year: 2017),
    ],
    results: ['200+ mums back to pain-free training'],
    rating: 5.0,
    reviews: 51,
    clientsCoached: 205,
    acceptingClients: false,
  ),
];
