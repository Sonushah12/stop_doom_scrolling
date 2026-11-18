import 'package:flutter/services.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/usage.dart';

abstract class WellbeingPlatform {
  Future<DeviceAccess> access();
  Future<List<InstalledApp>> apps();
  Future<Map<String, dynamic>> usage(Set<String> packages);
  Future<void> configure(
    WellbeingProfile profile, {
    required int health,
    required int focusMinutes,
  });
  Future<void> openPermission(String permission);
  Future<void> share(String text);
  Future<void> reset();
  Future<void> completeBreak();

  /// Switches the launcher name and icon to one of the built-in presets.
  Future<void> setAppIcon(String id);
}

class ScreenTimePlatform implements WellbeingPlatform {
  static const channel = MethodChannel('brainbloom/screen_time');
  @override
  Future<DeviceAccess> access() async {
    try {
      return DeviceAccess.fromJson(
        Map<String, dynamic>.from(
          await channel.invokeMapMethod<String, dynamic>('access') ?? {},
        ),
      );
    } on MissingPluginException {
      return const DeviceAccess();
    }
  }

  @override
  Future<List<InstalledApp>> apps() async =>
      (await channel.invokeListMethod<dynamic>('apps') ?? [])
          .map(
            (a) => InstalledApp.fromJson(Map<String, dynamic>.from(a as Map)),
          )
          .toList();
  @override
  Future<Map<String, dynamic>> usage(Set<String> packages) async =>
      Map<String, dynamic>.from(
        await channel.invokeMapMethod<String, dynamic>('usage', {
              'packages': packages.toList(),
            }) ??
            {},
      );
  @override
  Future<void> configure(
    WellbeingProfile profile, {
    required int health,
    required int focusMinutes,
  }) async {
    if (!(await access()).supported) return;
    await channel.invokeMethod<void>('configure', {
      ...profile.toJson(),
      'focusEnd': profile.session?.endsAt.millisecondsSinceEpoch ?? 0,
      'health': health,
      'focusMinutes': focusMinutes,
    });
  }

  @override
  Future<void> openPermission(String permission) =>
      channel.invokeMethod<void>('permission', permission);
  @override
  Future<void> share(String text) => channel.invokeMethod<void>('share', text);
  @override
  Future<void> reset() => channel.invokeMethod<void>('reset');
  @override
  Future<void> completeBreak() => channel.invokeMethod<void>('completeBreak');
  @override
  Future<void> setAppIcon(String id) async {
    if ((await access()).platform != 'android') return;
    await channel.invokeMethod<void>('appIcon', id);
  }
}
