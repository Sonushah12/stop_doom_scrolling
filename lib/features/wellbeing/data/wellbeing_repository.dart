import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';

abstract class ProfileStore {
  WellbeingProfile load();
  Future<void> save(WellbeingProfile profile);
}

class WellbeingRepository implements ProfileStore {
  WellbeingRepository(this.storage);
  final Box<dynamic> storage;
  @override
  WellbeingProfile load() {
    final raw = storage.get('profile');
    if (raw is! Map) return WellbeingProfile();
    try {
      return WellbeingProfile.fromJson(Map<String, dynamic>.from(raw));
    } on Object {
      return WellbeingProfile();
    }
  }

  @override
  Future<void> save(WellbeingProfile profile) async {
    await storage.put('profile', profile.toJson());
    await storage.flush(); // Complete only once the Hive record is durable.
  }

  static String export(WellbeingProfile profile) =>
      const JsonEncoder.withIndent('  ').convert(profile.toJson());
}
