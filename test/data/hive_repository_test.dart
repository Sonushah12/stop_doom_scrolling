import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:stop_doom_scrolling/features/wellbeing/data/wellbeing_repository.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/focus_session.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/schedule.dart';

void main() {
  test(
    'Hive persists a versioned profile and running session after closing and reopening',
    () async {
      final dir = await Directory.systemTemp.createTemp('bloom_hive_test');
      Hive.init(dir.path);
      var box = await Hive.openBox<dynamic>('profile_test');
      final profile = WellbeingProfile(
        onboarded: true,
        creatureName: 'Fern',
        blockedApps: {'example.social'},
        schedules: [
          BlockSchedule(
            id: '1',
            name: 'Sleep',
            startMinute: 1320,
            endMinute: 420,
            days: {1, 2},
          ),
        ],
        session: FocusSession(
          startedAt: DateTime(2026, 10, 7, 12),
          minutes: 25,
        ),
      );
      await WellbeingRepository(box).save(profile);
      await box.close();
      box = await Hive.openBox<dynamic>('profile_test');
      final restored = WellbeingRepository(box).load();
      expect(restored.toJson(), profile.toJson());
      await box.close();
      await dir.delete(recursive: true);
    },
  );
}
