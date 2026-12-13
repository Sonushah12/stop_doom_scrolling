import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:stop_doom_scrolling/features/wellbeing/data/wellbeing_repository.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/focus_session.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/growth.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/schedule.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/usage.dart';
import 'package:stop_doom_scrolling/platform/screen_time_platform.dart';

class WellbeingController extends ChangeNotifier {
  WellbeingController(this.store, this.platform, {DateTime Function()? clock})
    : now = clock ?? DateTime.now,
      profile = store.load() {
    _scheduleCompletion();
  }

  Timer? _completionTimer;
  Future<void>? _refreshFuture;
  Future<void>? _appsFuture;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _scheduleCompletion() {
    _completionTimer?.cancel();
    _completionTimer = null;
    if (_disposed) return;
    final session = profile.session;
    if (session != null) {
      _completionTimer = Timer(session.remaining(now()), () async {
        if (_disposed) return;
        try {
          await finishExpiredSession();
        } catch (_) {
          if (_disposed) return;
          error = 'Could not save your completed session. Please retry.';
          _notify();
        }
      });
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _completionTimer?.cancel();
    _completionTimer = null;
    super.dispose();
  }

  final ProfileStore store;
  final WellbeingPlatform platform;
  final DateTime Function() now;
  WellbeingProfile profile;
  DeviceAccess access = const DeviceAccess();
  List<InstalledApp> installedApps = const [];
  List<AppUsage> topApps = const [];
  List<UsageDay> week = const [];
  int distractionMinutes = 0,
      totalMinutes = 0,
      passes = 0,
      mindfulBreaks = 0,
      intercepted = 0;
  bool loading = false, saving = false;
  String? error;

  int get selectedCount => access.platform == 'ios'
      ? access.selectionCount
      : profile.blockedApps.length;
  int get focusToday => Growth.focusOn(profile.history, now());
  int get focusTotal => profile.history.fold(0, (sum, r) => sum + r.minutes);
  int get health => Growth.health(
    distractionMinutes: distractionMinutes,
    focusMinutes: focusToday,
    mindfulBreaks: mindfulBreaks,
    passes: passes,
    bonus: _bonus(profile),
  );
  int _bonus(WellbeingProfile p) =>
      p.boostedAt != null && Growth.sameDay(p.boostedAt!, now())
      ? Growth.boost
      : 0;
  bool get boostedToday => _bonus(profile) > 0;

  void clearError() {
    if (error == null) return;
    error = null;
    _notify();
  }

  /// Called after the user finishes a rewarded ad; once per day.
  Future<void> claimBoost() async {
    if (boostedToday) return;
    await update(profile.copyWith(boostedAt: now()));
  }

  Future<void> setAppIcon(String id) async {
    await platform.setAppIcon(id);
    await update(profile.copyWith(appIcon: id));
  }

  int get streak => Growth.streak(profile.history, now());
  int get stage => Growth.stage(focusTotal);
  bool get protecting =>
      profile.mindfulMode ||
      profile.session != null ||
      profile.schedules.any((s) => s.contains(now()));

  Future<void> refresh() {
    if (_disposed) return Future.value();
    return _refreshFuture ??= _runRefresh().whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<void> _runRefresh() async {
    loading = true;
    error = null;
    _notify();
    try {
      await finishExpiredSession();
      if (_disposed) return;

      access = await platform.access();
      if (_disposed) return;

      if (access.supported) {
        final data = await platform.usage(profile.blockedApps);
        if (_disposed) return;
        distractionMinutes =
            (((data['selectedMilliseconds'] as num?) ?? 0) / 60000).floor();
        totalMinutes = (((data['totalMilliseconds'] as num?) ?? 0) / 60000)
            .floor();
        passes = (data['passes'] as num?)?.toInt() ?? 0;
        mindfulBreaks = (data['breaks'] as num?)?.toInt() ?? 0;
        intercepted = (data['intercepted'] as num?)?.toInt() ?? 0;
        topApps = (data['apps'] as List? ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map((a) => AppUsage.fromJson(Map<String, dynamic>.from(a)))
            .toList();
        week = (data['days'] as List? ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map((d) => UsageDay.fromJson(Map<String, dynamic>.from(d)))
            .toList();
      }

      await finishExpiredSession();
      if (!_savingLocked && !_disposed) {
        await platform.configure(
          profile,
          health: health,
          focusMinutes: focusToday,
        );
      }
    } catch (_) {
      if (!_disposed) {
        error =
            'Could not refresh device data. Your saved settings are safe. Try again.';
      }
    } finally {
      loading = false;
      _notify();
    }
  }

  bool get _savingLocked => saving;

  Future<void> loadApps() {
    if (installedApps.isNotEmpty || _disposed) return Future.value();
    return _appsFuture ??= _runLoadApps().whenComplete(() {
      _appsFuture = null;
    });
  }

  Future<void> _runLoadApps() async {
    installedApps = await platform.apps();
    _notify();
  }

  Future<void> update(WellbeingProfile next) async {
    if (saving) throw StateError('A change is already being saved.');
    saving = true;
    error = null;
    _notify();
    final previous = profile;
    try {
      final nextFocusToday = Growth.focusOn(next.history, now());
      await platform.configure(
        next,
        health: Growth.health(
          distractionMinutes: distractionMinutes,
          focusMinutes: nextFocusToday,
          mindfulBreaks: mindfulBreaks,
          passes: passes,
          bonus: _bonus(next),
        ),
        focusMinutes: nextFocusToday,
      );
      await store.save(next);
      profile = next;
      _scheduleCompletion();
    } catch (e) {
      try {
        await platform.configure(
          previous,
          health: health,
          focusMinutes: focusToday,
        );
      } catch (_) {
        /* Report the failed save below. */
      }
      if (!_disposed) {
        error = 'Could not save this change. Please try again.';
      }
      rethrow;
    } finally {
      saving = false;
      _notify();
    }
  }

  Future<void> startFocus(int minutes) async {
    if (minutes < 1 || minutes > 180) {
      throw ArgumentError('Focus duration must be 1–180 minutes.');
    }
    await finishExpiredSession();
    if (profile.session != null) return;
    await update(
      profile.copyWith(
        session: FocusSession(startedAt: now(), minutes: minutes),
      ),
    );
  }

  Future<void> finishExpiredSession() async {
    final session = profile.session;
    if (session == null || session.endsAt.isAfter(now()) || saving) return;
    final history = [...profile.history];
    if (!history.any((r) => r.id == session.id)) {
      history.add(
        FocusRecord(
          id: session.id,
          endedAt: session.endsAt,
          minutes: session.minutes,
        ),
      );
    }
    // Bound local storage to one year; retain the newest records.
    final cutoff = now().subtract(const Duration(days: 366));
    await update(
      profile.copyWith(
        clearSession: true,
        history: history.where((r) => r.endedAt.isAfter(cutoff)).toList(),
      ),
    );
  }

  Future<void> cancelFocus() => update(profile.copyWith(clearSession: true));

  Future<void> saveSchedule(BlockSchedule schedule) => update(
    profile.copyWith(
      schedules: [
        ...profile.schedules.where((s) => s.id != schedule.id),
        schedule,
      ],
    ),
  );

  Future<void> removeSchedule(String id) => update(
    profile.copyWith(
      schedules: profile.schedules.where((s) => s.id != id).toList(),
    ),
  );

  Future<void> export() => platform.share(WellbeingRepository.export(profile));

  Future<void> reset() async {
    await platform.reset();
    await update(WellbeingProfile());
    distractionMinutes = 0;
    totalMinutes = 0;
    passes = 0;
    mindfulBreaks = 0;
    intercepted = 0;
    topApps = const [];
    week = const [];
    await refresh();
  }
}
