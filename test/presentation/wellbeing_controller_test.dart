import 'package:flutter_test/flutter_test.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/focus_session.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/schedule.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/usage.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';
import '../support/fakes.dart';

void main() {
  testWidgets('deadline credits focus while the focus screen is not mounted', (
    tester,
  ) async {
    var clock = DateTime(2026, 10, 7, 12);
    final c = WellbeingController(
      MemoryStore(),
      FakePlatform(),
      clock: () => clock,
    );
    await c.startFocus(1);
    clock = clock.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(c.profile.session, isNull);
    expect(c.profile.history.single.minutes, 1);
    c.dispose();
  });

  test('focus survives restart and credits completion exactly once', () async {
    var clock = DateTime(2026, 10, 7, 23, 59);
    final store = MemoryStore();
    final native = FakePlatform();
    final first = WellbeingController(store, native, clock: () => clock);
    await first.startFocus(2);
    first.dispose();
    clock = DateTime(2026, 10, 8, 0, 2);
    final restarted = WellbeingController(store, native, clock: () => clock);
    await restarted.finishExpiredSession();
    await restarted.finishExpiredSession();
    expect(restarted.profile.session, isNull);
    expect(restarted.profile.history.length, 1);
    expect(restarted.focusToday, 2);
    expect(native.configured?.session, isNull);
    restarted.dispose();
  });

  test('early cancellation earns no credit', () async {
    final c = WellbeingController(MemoryStore(), FakePlatform());
    await c.startFocus(25);
    await c.cancelFocus();
    expect(c.profile.history, isEmpty);
    expect(c.profile.session, isNull);
    c.dispose();
  });

  test('startFocus validates bounds and ignores duplicate active session', () async {
    final c = WellbeingController(MemoryStore(), FakePlatform());
    await expectLater(c.startFocus(0), throwsArgumentError);
    await expectLater(c.startFocus(181), throwsArgumentError);
    await c.startFocus(15);
    final startedAt = c.profile.session!.startedAt;
    await c.startFocus(30);
    expect(c.profile.session!.minutes, 15);
    expect(c.profile.session!.startedAt, startedAt);
    c.dispose();
  });

  test('finishExpiredSession prunes history older than 366 days', () async {
    final now = DateTime(2026, 10, 7, 12);
    final store = MemoryStore(
      WellbeingProfile(
        history: [
          FocusRecord(
            id: 'old',
            endedAt: now.subtract(const Duration(days: 367)),
            minutes: 25,
          ),
          FocusRecord(
            id: 'recent',
            endedAt: now.subtract(const Duration(days: 10)),
            minutes: 30,
          ),
        ],
        session: FocusSession(
          startedAt: now.subtract(const Duration(minutes: 20)),
          minutes: 15,
        ),
      ),
    );
    final c = WellbeingController(store, FakePlatform(), clock: () => now);
    await c.finishExpiredSession();
    expect(c.profile.history.map((r) => r.id).toList(), ['recent', c.profile.history.last.id]);
    expect(c.profile.history.any((r) => r.id == 'old'), false);
    expect(c.focusTotal, 45);
    expect(c.stage, 1);
    c.dispose();
  });

  test(
    'failed Hive save leaves profile unchanged and rolls native configuration back',
    () async {
      final store = MemoryStore();
      final native = FakePlatform();
      final c = WellbeingController(store, native);
      store.fail = true;
      await expectLater(
        c.update(c.profile.copyWith(creatureName: 'New name')),
        throwsStateError,
      );
      expect(c.profile.creatureName, 'Bloom');
      expect(native.configured?.creatureName, 'Bloom');
      expect(c.saving, false);
      c.dispose();
    },
  );

  test(
    'failed native configuration cannot persist misleading protection',
    () async {
      final store = MemoryStore(WellbeingProfile(mindfulMode: false));
      final native = FakePlatform()..fail = true;
      final c = WellbeingController(store, native);
      await expectLater(
        c.update(c.profile.copyWith(mindfulMode: true)),
        throwsStateError,
      );
      expect(store.profile.mindfulMode, false);
      expect(c.saving, false);
      c.dispose();
    },
  );

  test('refresh uses real platform data, handles failure, and clears error', () async {
    final native = FakePlatform();
    final c = WellbeingController(MemoryStore(), native);
    await c.refresh();
    expect(c.distractionMinutes, 15);
    expect(c.totalMinutes, 30);
    expect(c.health, 95);
    expect(c.loading, false);
    expect(c.error, isNull);

    native.usageFail = true;
    await c.refresh();
    expect(c.loading, false);
    expect(c.error, isNotNull);

    c.clearError();
    expect(c.error, isNull);
    c.dispose();
  });

  test('rewarded boost adds health once and expires the next day', () async {
    var clock = DateTime(2026, 11, 18, 20);
    final c = WellbeingController(
      MemoryStore(WellbeingProfile()),
      FakePlatform(),
      clock: () => clock,
    );
    c.distractionMinutes = 60; // health 80 before the boost
    expect(c.health, 80);
    await c.claimBoost();
    expect(c.boostedToday, true);
    expect(c.health, 90);
    await c.claimBoost(); // a second ad the same day adds nothing
    expect(c.health, 90);
    clock = DateTime(2026, 11, 19, 8);
    expect(c.boostedToday, false);
    expect(c.health, 80);
    c.dispose();
  });

  test('companion look and app icon persist through JSON and guard failures', () async {
    final native = FakePlatform();
    final store = MemoryStore();
    final c = WellbeingController(store, native);
    await c.update(
      c.profile.copyWith(
        look: const CompanionLook(color: 2, shape: 1, accessory: 3),
      ),
    );
    await c.setAppIcon('stillpoint');
    expect(native.appIcon, 'stillpoint');
    final restored = WellbeingProfile.fromJson(store.profile.toJson());
    expect(restored.look.color, 2);
    expect(restored.look.shape, 1);
    expect(restored.look.accessory, 3);
    expect(restored.appIcon, 'stillpoint');
    expect(WellbeingProfile.fromJson({}).look.color, 0);

    native.setAppIconFail = true;
    await expectLater(c.setAppIcon('brainbloom'), throwsStateError);
    expect(c.profile.appIcon, 'stillpoint');
    c.dispose();
  });

  test('schedules, protecting flag, iOS selectionCount, loadApps, export, and reset', () async {
    final now = DateTime(2026, 10, 5, 10); // Monday 10:00
    final native = FakePlatform()
      ..accessResult = const DeviceAccess(
        platform: 'ios',
        usage: false,
        blocking: true,
        selectionCount: 4,
      );
    final c = WellbeingController(
      MemoryStore(WellbeingProfile(mindfulMode: false, blockedApps: {'a'})),
      native,
      clock: () => now,
    );
    await c.refresh();
    expect(c.selectedCount, 4);
    expect(c.protecting, false);

    final rule = BlockSchedule(
      id: 's1',
      name: 'Work',
      startMinute: 540,
      endMinute: 1020,
      days: {1},
    );
    await c.saveSchedule(rule);
    expect(c.protecting, true);

    await c.saveSchedule(rule.withEnabled(false));
    expect(c.protecting, false);

    await c.removeSchedule('s1');
    expect(c.profile.schedules, isEmpty);

    await Future.wait([c.loadApps(), c.loadApps()]);
    expect(native.appsCallCount, 1);
    expect(c.installedApps.length, 1);

    await c.export();
    expect(native.sharedTexts.single, contains('"creatureName": "Bloom"'));

    await c.reset();
    expect(native.resetCount, 1);
    expect(c.profile.onboarded, false);
    expect(c.passes, 0);
    expect(c.mindfulBreaks, 0);
    expect(c.intercepted, 0);
    c.dispose();
  });
}
