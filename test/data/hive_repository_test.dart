import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:stop_doom_scrolling/features/wellbeing/data/wellbeing_repository.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/focus_session.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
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

  test(
    'Hive repository falls back gracefully when profile is missing or corrupted',
    () async {
      final dir = await Directory.systemTemp.createTemp('bloom_hive_corrupt');
      Hive.init(dir.path);
      final box = await Hive.openBox<dynamic>('profile_corrupt_test');
      final repo = WellbeingRepository(box);

      expect(repo.load().toJson(), WellbeingProfile().toJson());

      await box.put('profile', 'not-a-map');
      expect(repo.load().toJson(), WellbeingProfile().toJson());

      await box.put('profile', {
        'onboarded': true,
        'creatureName': 'Moss',
        'schedules': [
          {'id': 'bad', 'startMinute': 10, 'endMinute': 10, 'days': []},
          {
            'id': 'ok',
            'name': 'Focus',
            'startMinute': 540,
            'endMinute': 600,
            'days': [1, 2],
          },
        ],
        'history': [
          {'id': 'bad-record'},
          {
            'id': 'r1',
            'endedAt': DateTime(2026, 10, 7, 12).toIso8601String(),
            'minutes': 25,
          },
        ],
        'session': {'startedAt': 'bad-date', 'minutes': 20},
      });

      final loaded = repo.load();
      expect(loaded.onboarded, true);
      expect(loaded.creatureName, 'Moss');
      expect(loaded.schedules.length, 1);
      expect(loaded.schedules.single.id, 'ok');
      expect(loaded.history.length, 1);
      expect(loaded.history.single.id, 'r1');
      expect(loaded.session, isNull);

      final exported = WellbeingRepository.export(loaded);
      final decoded = jsonDecode(exported) as Map<String, dynamic>;
      expect(WellbeingProfile.fromJson(decoded).toJson(), loaded.toJson());

      await box.close();
      await dir.delete(recursive: true);
    },
  );
}
