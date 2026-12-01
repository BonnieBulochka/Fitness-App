enum CoachMessageKind { weeklyReview, chat }

/// One message in the coach conversation. Weekly reviews are replies to a
/// check-in; chat messages are questions and answers in between.
class CoachMessage {
  final String id;
  final DateTime at;
  final bool fromUser;
  final String text;
  final CoachMessageKind kind;
  final bool lifeCoach;
  final String? checkInId;

  /// New macro targets the coach proposes; the user can apply them.
  final Map<String, double>? proposedGoals;

  const CoachMessage({
    required this.id,
    required this.at,
    required this.fromUser,
    required this.text,
    this.kind = CoachMessageKind.chat,
    this.lifeCoach = false,
    this.checkInId,
    this.proposedGoals,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'at': at.toIso8601String(),
    'fromUser': fromUser,
    'text': text,
    'kind': kind.name,
    'lifeCoach': lifeCoach,
    'checkInId': checkInId,
    'proposedGoals': proposedGoals,
  };

  factory CoachMessage.fromJson(Map<String, dynamic> j) => CoachMessage(
    id: j['id'] as String,
    at: DateTime.parse(j['at'] as String),
    fromUser: j['fromUser'] as bool,
    text: j['text'] as String,
    kind: CoachMessageKind.values.byName(j['kind'] as String? ?? 'chat'),
    lifeCoach: j['lifeCoach'] as bool? ?? false,
    checkInId: j['checkInId'] as String?,
    proposedGoals: (j['proposedGoals'] as Map?)?.map((k, v) => MapEntry(k as String, (v as num).toDouble())),
  );
}
