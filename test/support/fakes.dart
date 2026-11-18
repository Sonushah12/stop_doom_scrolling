import 'package:stop_doom_scrolling/features/wellbeing/data/wellbeing_repository.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/usage.dart';
import 'package:stop_doom_scrolling/platform/screen_time_platform.dart';

class MemoryStore implements ProfileStore {
  MemoryStore([WellbeingProfile? profile])
    : profile = profile ?? WellbeingProfile();
  WellbeingProfile profile;
  bool fail = false;
  @override
  WellbeingProfile load() => profile;
  @override
  Future<void> save(WellbeingProfile value) async {
    if (fail) throw StateError('disk full');
    profile = value;
  }
}

class FakePlatform implements WellbeingPlatform {
  WellbeingProfile? configured;
  bool fail = false;
  int configurationCount = 0;
  @override
  Future<DeviceAccess> access() async =>
      const DeviceAccess(platform: 'android', usage: true, blocking: true);
  @override
  Future<List<InstalledApp>> apps() async => const [
    InstalledApp(packageName: 'example.social', name: 'Social'),
  ];
  @override
  Future<Map<String, dynamic>> usage(Set<String> packages) async => {
    'selectedMilliseconds': 900000,
    'totalMilliseconds': 1800000,
  };
  @override
  Future<void> configure(
    WellbeingProfile profile, {
    required int health,
    required int focusMinutes,
  }) async {
    if (fail) throw StateError('native unavailable');
    configured = profile;
    configurationCount++;
  }

  @override
  Future<void> openPermission(String permission) async {}
  @override
  Future<void> share(String text) async {}
  @override
  Future<void> reset() async {}
  @override
  Future<void> completeBreak() async {}
  String? appIcon;
  @override
  Future<void> setAppIcon(String id) async => appIcon = id;
}
