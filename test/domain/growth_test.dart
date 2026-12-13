import 'package:flutter_test/flutter_test.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/focus_session.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/growth.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/usage.dart';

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
        distractionMinutes: 30,
        focusMinutes: 11,
        mindfulBreaks: 0,
        passes: 0,
        bonus: Growth.boost,
      ),
      100,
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

  test('mood and stage thresholds match domain milestones', () {
    expect(Growth.mood(85), 'Thriving');
    expect(Growth.mood(84), 'Happy');
    expect(Growth.mood(65), 'Happy');
    expect(Growth.mood(64), 'Steady');
    expect(Growth.mood(45), 'Steady');
    expect(Growth.mood(44), 'Tired');
    expect(Growth.mood(25), 'Tired');
    expect(Growth.mood(24), 'Resting');
    expect(Growth.mood(0), 'Resting');

    expect(Growth.stage(0), 0);
    expect(Growth.stage(29), 0);
    expect(Growth.stage(30), 1);
    expect(Growth.stage(119), 1);
    expect(Growth.stage(120), 2);
    expect(Growth.stage(299), 2);
    expect(Growth.stage(300), 3);
    expect(Growth.stage(599), 3);
    expect(Growth.stage(600), 4);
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

  test('streak crosses month and year boundaries without DST drift', () {
    final records = [
      FocusRecord(id: '1', endedAt: DateTime(2026, 12, 30, 23), minutes: 15),
      FocusRecord(id: '2', endedAt: DateTime(2026, 12, 31, 9), minutes: 20),
      FocusRecord(id: '3', endedAt: DateTime(2027, 1, 1, 8), minutes: 30),
    ];
    expect(Growth.streak(records, DateTime(2027, 1, 1, 20)), 3);
    expect(
      Growth.focusOn([
        ...records,
        FocusRecord(id: '4', endedAt: DateTime(2027, 1, 1, 18), minutes: 10),
      ], DateTime(2027, 1, 1)),
      40,
    );
  });

  test('profile and usage JSON parsing enforce bounds and safe defaults', () {
    final profile = WellbeingProfile.fromJson({
      'creatureName': '   ',
      'appIcon': '',
      'dailyGoal': 999,
      'estimatedHours': 0,
      'mindfulMode': false,
      'blockedApps': ['a.b', 123, 'c.d'],
    });
    expect(profile.creatureName, 'Bloom');
    expect(profile.appIcon, 'unscroll');
    expect(profile.dailyGoal, 240);
    expect(profile.estimatedHours, 1);
    expect(profile.mindfulMode, false);
    expect(profile.blockedApps, {'a.b', 'c.d'});

    final session = FocusSession(
      startedAt: DateTime(2026, 10, 7, 12, 0),
      minutes: 10,
    );
    expect(
      session.remaining(DateTime(2026, 10, 7, 12, 3)),
      const Duration(minutes: 7),
    );
    expect(session.remaining(DateTime(2026, 10, 7, 12, 15)), Duration.zero);

    final app = InstalledApp.fromJson({'packageName': 'x.y'});
    expect(app.packageName, 'x.y');
    expect(app.name, '');

    final usage = AppUsage.fromJson({
      'packageName': 'x.y',
      'name': 'App',
      'milliseconds': 125000,
    });
    expect(usage.minutes, 2);

    final day = UsageDay.fromJson({'date': 1700000000000, 'milliseconds': 60000});
    expect(day.minutes, 1);

    expect(const DeviceAccess(platform: 'android').supported, true);
    expect(const DeviceAccess(platform: 'ios').supported, true);
    expect(const DeviceAccess().supported, false);
  });
}
