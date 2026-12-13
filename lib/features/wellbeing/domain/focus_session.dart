class FocusSession {
  const FocusSession({required this.startedAt, required this.minutes});
  final DateTime startedAt;
  final int minutes;
  String get id => startedAt.millisecondsSinceEpoch.toString();
  DateTime get endsAt => startedAt.add(Duration(minutes: minutes));
  Duration remaining(DateTime now) =>
      endsAt.isAfter(now) ? endsAt.difference(now) : Duration.zero;
  Map<String, dynamic> toJson() => {
    'startedAt': startedAt.toIso8601String(),
    'minutes': minutes,
  };
  factory FocusSession.fromJson(Map<String, dynamic> json) {
    final minutes = (json['minutes'] as num).toInt();
    if (minutes <= 0) {
      throw const FormatException('Focus session duration must be positive.');
    }
    return FocusSession(
      startedAt: DateTime.parse(json['startedAt'] as String),
      minutes: minutes,
    );
  }
}

class FocusRecord {
  const FocusRecord({
    required this.id,
    required this.endedAt,
    required this.minutes,
  });
  final String id;
  final DateTime endedAt;
  final int minutes;
  Map<String, dynamic> toJson() => {
    'id': id,
    'endedAt': endedAt.toIso8601String(),
    'minutes': minutes,
  };
  factory FocusRecord.fromJson(Map<String, dynamic> json) => FocusRecord(
    id: json['id'] as String,
    endedAt: DateTime.parse(json['endedAt'] as String),
    minutes: (json['minutes'] as num).toInt(),
  );
}
