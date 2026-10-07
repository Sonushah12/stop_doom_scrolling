import 'package:flutter_test/flutter_test.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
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
  test('refresh uses real platform data', () async {
    final c = WellbeingController(MemoryStore(), FakePlatform());
    await c.refresh();
    expect(c.distractionMinutes, 15);
    expect(c.totalMinutes, 30);
    expect(c.health, 95);
    expect(c.loading, false);
    c.dispose();
  });
}
