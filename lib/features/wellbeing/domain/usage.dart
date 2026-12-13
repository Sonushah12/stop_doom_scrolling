class InstalledApp {
  const InstalledApp({required this.packageName, required this.name});
  final String packageName, name;
  factory InstalledApp.fromJson(Map<String, dynamic> json) => InstalledApp(
    packageName: json['packageName'] as String? ?? '',
    name: json['name'] as String? ?? '',
  );
}

class AppUsage {
  const AppUsage({
    required this.packageName,
    required this.name,
    required this.minutes,
  });
  final String packageName, name;
  final int minutes;
  factory AppUsage.fromJson(Map<String, dynamic> json) => AppUsage(
    packageName: json['packageName'] as String? ?? '',
    name: json['name'] as String? ?? '',
    minutes: (((json['milliseconds'] as num?) ?? 0) / 60000).floor(),
  );
}

class UsageDay {
  const UsageDay({required this.date, required this.minutes});
  final DateTime date;
  final int minutes;
  factory UsageDay.fromJson(Map<String, dynamic> json) => UsageDay(
    date: DateTime.fromMillisecondsSinceEpoch(
      (json['date'] as num?)?.toInt() ?? 0,
    ),
    minutes: (((json['milliseconds'] as num?) ?? 0) / 60000).floor(),
  );
}

class DeviceAccess {
  const DeviceAccess({
    this.platform = 'unsupported',
    this.usage = false,
    this.blocking = false,
    this.selectionCount = 0,
  });
  final String platform;
  final bool usage, blocking;
  final int selectionCount;
  bool get supported => platform == 'android' || platform == 'ios';
  factory DeviceAccess.fromJson(Map<String, dynamic> json) => DeviceAccess(
    platform: json['platform'] as String? ?? 'unsupported',
    usage: json['usage'] == true,
    blocking: json['blocking'] == true,
    selectionCount: (json['selectionCount'] as num?)?.toInt() ?? 0,
  );
}
