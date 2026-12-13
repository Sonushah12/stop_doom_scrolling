import 'focus_session.dart';
import 'schedule.dart';

/// User-chosen companion appearance; indices into the companion palettes.
class CompanionLook {
  const CompanionLook({this.color = 0, this.shape = 0, this.accessory = 0});
  final int color, shape, accessory;
  CompanionLook copyWith({int? color, int? shape, int? accessory}) =>
      CompanionLook(
        color: color ?? this.color,
        shape: shape ?? this.shape,
        accessory: accessory ?? this.accessory,
      );
  Map<String, dynamic> toJson() => {
    'color': color,
    'shape': shape,
    'accessory': accessory,
  };
  factory CompanionLook.fromJson(Map<String, dynamic> json) => CompanionLook(
    color: (json['color'] as num?)?.toInt() ?? 0,
    shape: (json['shape'] as num?)?.toInt() ?? 0,
    accessory: (json['accessory'] as num?)?.toInt() ?? 0,
  );
}

class WellbeingProfile {
  WellbeingProfile({
    this.onboarded = false,
    this.creatureName = 'Bloom',
    this.dailyGoal = 60,
    this.estimatedHours = 4,
    this.mindfulMode = true,
    this.strict = false,
    this.reduceMotion = false,
    this.lightTheme = false,
    this.look = const CompanionLook(),
    this.appIcon = 'unscroll',
    this.boostedAt,
    Set<String> blockedApps = const {},
    List<BlockSchedule> schedules = const [],
    List<FocusRecord> history = const [],
    this.session,
  }) : blockedApps = Set.unmodifiable(blockedApps),
       schedules = List.unmodifiable(schedules),
       history = List.unmodifiable(history);
  final bool onboarded, mindfulMode, strict, reduceMotion, lightTheme;
  final String creatureName, appIcon;
  final CompanionLook look;

  /// When a rewarded ad last boosted the companion.
  final DateTime? boostedAt;
  final int dailyGoal, estimatedHours;
  final Set<String> blockedApps;
  final List<BlockSchedule> schedules;
  final List<FocusRecord> history;
  final FocusSession? session;
  WellbeingProfile copyWith({
    bool? onboarded,
    String? creatureName,
    int? dailyGoal,
    int? estimatedHours,
    bool? mindfulMode,
    bool? strict,
    bool? reduceMotion,
    bool? lightTheme,
    CompanionLook? look,
    String? appIcon,
    DateTime? boostedAt,
    Set<String>? blockedApps,
    List<BlockSchedule>? schedules,
    List<FocusRecord>? history,
    FocusSession? session,
    bool clearSession = false,
  }) => WellbeingProfile(
    onboarded: onboarded ?? this.onboarded,
    creatureName: creatureName ?? this.creatureName,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    estimatedHours: estimatedHours ?? this.estimatedHours,
    mindfulMode: mindfulMode ?? this.mindfulMode,
    strict: strict ?? this.strict,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    lightTheme: lightTheme ?? this.lightTheme,
    look: look ?? this.look,
    appIcon: appIcon ?? this.appIcon,
    boostedAt: boostedAt ?? this.boostedAt,
    blockedApps: blockedApps ?? this.blockedApps,
    schedules: schedules ?? this.schedules,
    history: history ?? this.history,
    session: clearSession ? null : session ?? this.session,
  );
  Map<String, dynamic> toJson() => {
    'version': 1,
    'onboarded': onboarded,
    'creatureName': creatureName,
    'dailyGoal': dailyGoal,
    'estimatedHours': estimatedHours,
    'mindfulMode': mindfulMode,
    'strict': strict,
    'reduceMotion': reduceMotion,
    'lightTheme': lightTheme,
    'look': look.toJson(),
    'appIcon': appIcon,
    'boostedAt': boostedAt?.millisecondsSinceEpoch,
    'blockedApps': blockedApps.toList(),
    'schedules': schedules.map((s) => s.toJson()).toList(),
    'history': history.map((r) => r.toJson()).toList(),
    'session': session?.toJson(),
  };

  static List<T> _parseList<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) parse,
  ) {
    if (raw is! List) return const [];
    final items = <T>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      try {
        items.add(parse(Map<String, dynamic>.from(entry)));
      } on Object {
        // Skip a single malformed entry rather than discarding the profile.
      }
    }
    return items;
  }

  static FocusSession? _parseSession(dynamic raw) {
    if (raw is! Map) return null;
    try {
      return FocusSession.fromJson(Map<String, dynamic>.from(raw));
    } on Object {
      return null;
    }
  }

  factory WellbeingProfile.fromJson(Map<String, dynamic> json) {
    final rawName = json['creatureName'];
    final creatureName = rawName is String && rawName.trim().isNotEmpty
        ? rawName
        : 'Bloom';
    final rawIcon = json['appIcon'];
    final appIcon = rawIcon is String && rawIcon.isNotEmpty
        ? rawIcon
        : 'unscroll';
    return WellbeingProfile(
      onboarded: json['onboarded'] == true,
      creatureName: creatureName,
      dailyGoal: ((json['dailyGoal'] as num?)?.toInt() ?? 60).clamp(5, 240),
      estimatedHours: ((json['estimatedHours'] as num?)?.toInt() ?? 4).clamp(
        1,
        12,
      ),
      mindfulMode: json['mindfulMode'] != false,
      strict: json['strict'] == true,
      reduceMotion: json['reduceMotion'] == true,
      lightTheme: json['lightTheme'] == true,
      look: json['look'] is Map
          ? CompanionLook.fromJson(
              Map<String, dynamic>.from(json['look'] as Map),
            )
          : const CompanionLook(),
      appIcon: appIcon,
      boostedAt: json['boostedAt'] is num
          ? DateTime.fromMillisecondsSinceEpoch(
              (json['boostedAt'] as num).toInt(),
            )
          : null,
      blockedApps: (json['blockedApps'] as List? ?? const [])
          .whereType<String>()
          .toSet(),
      schedules: _parseList(json['schedules'], BlockSchedule.fromJson),
      history: _parseList(json['history'], FocusRecord.fromJson),
      session: _parseSession(json['session']),
    );
  }
}
