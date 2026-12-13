import 'focus_session.dart';

abstract final class Growth {
  static int health({
    required int distractionMinutes,
    required int focusMinutes,
    required int mindfulBreaks,
    required int passes,
    int bonus = 0,
  }) =>
      (100 -
              (distractionMinutes ~/ 15) * 5 +
              (focusMinutes / 2).floor() +
              mindfulBreaks * 3 -
              passes * 8 +
              bonus)
          .clamp(0, 100);

  /// Health points a rewarded ad adds for the rest of that day.
  static const boost = 10;
  static String mood(int health) => switch (health) {
    >= 85 => 'Thriving',
    >= 65 => 'Happy',
    >= 45 => 'Steady',
    >= 25 => 'Tired',
    _ => 'Resting',
  };
  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  static int focusOn(List<FocusRecord> records, DateTime date) => records
      .where((r) => sameDay(r.endedAt, date))
      .fold(0, (sum, r) => sum + r.minutes);
  static int streak(List<FocusRecord> records, DateTime now) {
    final dates = records
        .map(
          (r) => DateTime.utc(r.endedAt.year, r.endedAt.month, r.endedAt.day),
        )
        .toSet();
    var date = DateTime.utc(now.year, now.month, now.day);
    if (!dates.contains(date)) date = date.subtract(const Duration(days: 1));
    var count = 0;
    while (dates.contains(date)) {
      count++;
      date = date.subtract(const Duration(days: 1));
    }
    return count;
  }

  static int stage(int lifetimeFocusMinutes) => switch (lifetimeFocusMinutes) {
    >= 600 => 4,
    >= 300 => 3,
    >= 120 => 2,
    >= 30 => 1,
    _ => 0,
  };
}
