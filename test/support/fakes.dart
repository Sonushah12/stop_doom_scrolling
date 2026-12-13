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
  bool appsFail = false;
  bool usageFail = false;
  bool setAppIconFail = false;
  int configurationCount = 0;
  int appsCallCount = 0;
  int resetCount = 0;
  int completeBreakCount = 0;
  final List<String> openedPermissions = [];
  final List<String> sharedTexts = [];

  DeviceAccess accessResult = const DeviceAccess(
    platform: 'android',
    usage: true,
    blocking: true,
  );
  List<InstalledApp> appsResult = const [
    InstalledApp(packageName: 'example.social', name: 'Social'),
  ];
  Map<String, dynamic> usageResult = {
    'selectedMilliseconds': 900000,
    'totalMilliseconds': 1800000,
  };

  @override
  Future<DeviceAccess> access() async => accessResult;

  @override
  Future<List<InstalledApp>> apps() async {
    appsCallCount++;
    if (appsFail) throw StateError('cannot list apps');
    return appsResult;
  }

  @override
  Future<Map<String, dynamic>> usage(Set<String> packages) async {
    if (usageFail) throw StateError('usage unavailable');
    return usageResult;
  }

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
  Future<void> openPermission(String permission) async {
    openedPermissions.add(permission);
  }

  @override
  Future<void> share(String text) async {
    sharedTexts.add(text);
  }

  @override
  Future<void> reset() async {
    resetCount++;
  }

  @override
  Future<void> completeBreak() async {
    completeBreakCount++;
  }

  String? appIcon;
  @override
  Future<void> setAppIcon(String id) async {
    if (setAppIconFail) throw StateError('cannot switch icon');
    appIcon = id;
  }
}
