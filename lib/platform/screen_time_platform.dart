import 'dart:async';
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
  static const _quickTimeout = Duration(seconds: 5);
  static const _writeTimeout = Duration(seconds: 10);
  static const _queryTimeout = Duration(seconds: 15);

  String? _platform;

  Future<String> _resolvePlatform() async {
    final cached = _platform;
    if (cached != null) return cached;
    return (await access()).platform;
  }

  @override
  Future<DeviceAccess> access() async {
    try {
      final raw = await channel
          .invokeMapMethod<String, dynamic>('access')
          .timeout(_quickTimeout);
      final result = DeviceAccess.fromJson(
        Map<String, dynamic>.from(raw ?? const {}),
      );
      _platform = result.platform;
      return result;
    } on MissingPluginException {
      _platform = 'unsupported';
      return const DeviceAccess();
    }
  }

  @override
  Future<List<InstalledApp>> apps() async {
    try {
      final raw =
          await channel
              .invokeListMethod<dynamic>('apps')
              .timeout(_queryTimeout) ??
          const [];
      return raw
          .whereType<Map<dynamic, dynamic>>()
          .map((a) => InstalledApp.fromJson(Map<String, dynamic>.from(a)))
          .where((a) => a.packageName.isNotEmpty)
          .toList();
    } on MissingPluginException {
      return const [];
    }
  }

  @override
  Future<Map<String, dynamic>> usage(Set<String> packages) async {
    try {
      final raw = await channel
          .invokeMapMethod<String, dynamic>('usage', {
            'packages': packages.toList(),
          })
          .timeout(_queryTimeout);
      return Map<String, dynamic>.from(raw ?? const {});
    } on MissingPluginException {
      return const {};
    }
  }

  @override
  Future<void> configure(
    WellbeingProfile profile, {
    required int health,
    required int focusMinutes,
  }) async {
    final platform = await _resolvePlatform();
    if (platform != 'android' && platform != 'ios') return;
    await channel
        .invokeMethod<void>('configure', {
          ...profile.toJson(),
          'focusEnd': profile.session?.endsAt.millisecondsSinceEpoch ?? 0,
          'health': health,
          'focusMinutes': focusMinutes,
        })
        .timeout(_writeTimeout);
  }

  @override
  Future<void> openPermission(String permission) async {
    try {
      await channel
          .invokeMethod<void>('permission', permission)
          .timeout(_writeTimeout);
    } on MissingPluginException {
      // Unsupported platform.
    }
  }

  @override
  Future<void> share(String text) async {
    try {
      await channel.invokeMethod<void>('share', text).timeout(_writeTimeout);
    } on MissingPluginException {
      // Unsupported platform.
    }
  }

  @override
  Future<void> reset() async {
    try {
      await channel.invokeMethod<void>('reset').timeout(_writeTimeout);
    } on MissingPluginException {
      // Unsupported platform.
    }
  }

  @override
  Future<void> completeBreak() async {
    try {
      await channel.invokeMethod<void>('completeBreak').timeout(_writeTimeout);
    } on MissingPluginException {
      // Unsupported platform.
    }
  }

  @override
  Future<void> setAppIcon(String id) async {
    if (await _resolvePlatform() != 'android') return;
    await channel.invokeMethod<void>('appIcon', id).timeout(_writeTimeout);
  }
}
