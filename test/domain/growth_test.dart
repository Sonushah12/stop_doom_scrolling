import 'package:flutter_test/flutter_test.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/growth.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/focus_session.dart';

void main() {
  test('growth uses complete thresholds and caps at both ends', () {
    expect(
      Growth.health(
        distractionMinutes: 14,
        focusMinutes: 0,
        mindfulBreaks: 0,
        passes: 0,
      ),
      100,
    );
    expect(
      Growth.health(
        distractionMinutes: 30,
        focusMinutes: 10,
        mindfulBreaks: 1,
        passes: 1,
      ),
      90,
    );
    expect(
      Growth.health(
        distractionMinutes: 9999,
        focusMinutes: 0,
        mindfulBreaks: 0,
        passes: 0,
      ),
      0,
    );
    expect(
      Growth.health(
        distractionMinutes: 0,
        focusMinutes: 999,
        mindfulBreaks: 0,
        passes: 0,
      ),
      100,
    );
  });
  test(
    'streak counts distinct days, allows today not completed, stops at gaps',
    () {
      final records = [
        for (final d in [3, 5, 6, 6])
          FocusRecord(id: '$d', endedAt: DateTime(2026, 10, d), minutes: 25),
      ];
      expect(Growth.streak(records, DateTime(2026, 10, 7)), 2);
      expect(Growth.streak(records, DateTime(2026, 10, 8)), 0);
    },
  );
}
