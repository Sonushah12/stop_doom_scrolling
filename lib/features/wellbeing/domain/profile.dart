import 'focus_session.dart';
import 'schedule.dart';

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
    Set<String> blockedApps = const {},
    List<BlockSchedule> schedules = const [],
    List<FocusRecord> history = const [],
    this.session,
  }) : blockedApps = Set.unmodifiable(blockedApps),
       schedules = List.unmodifiable(schedules),
       history = List.unmodifiable(history);
  final bool onboarded, mindfulMode, strict, reduceMotion, lightTheme;
  final String creatureName;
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
    'blockedApps': blockedApps.toList(),
    'schedules': schedules.map((s) => s.toJson()).toList(),
    'history': history.map((r) => r.toJson()).toList(),
    'session': session?.toJson(),
  };
  factory WellbeingProfile.fromJson(
    Map<String, dynamic> json,
  ) => WellbeingProfile(
    onboarded: json['onboarded'] == true,
    creatureName: json['creatureName'] as String? ?? 'Bloom',
    dailyGoal: (json['dailyGoal'] as int? ?? 60).clamp(5, 240),
    estimatedHours: (json['estimatedHours'] as int? ?? 4).clamp(1, 12),
    mindfulMode: json['mindfulMode'] != false,
    strict: json['strict'] == true,
    reduceMotion: json['reduceMotion'] == true,
    lightTheme: json['lightTheme'] == true,
    blockedApps: (json['blockedApps'] as List? ?? []).cast<String>().toSet(),
    schedules: (json['schedules'] as List? ?? [])
        .map((s) => BlockSchedule.fromJson(Map<String, dynamic>.from(s as Map)))
        .toList(),
    history: (json['history'] as List? ?? [])
        .map((r) => FocusRecord.fromJson(Map<String, dynamic>.from(r as Map)))
        .toList(),
    session: json['session'] == null
        ? null
        : FocusSession.fromJson(
            Map<String, dynamic>.from(json['session'] as Map),
          ),
  );
}
