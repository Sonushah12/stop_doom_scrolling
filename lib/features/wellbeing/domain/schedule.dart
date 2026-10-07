class BlockSchedule {
  BlockSchedule({
    required this.id,
    required this.name,
    required this.startMinute,
    required this.endMinute,
    required Set<int> days,
    this.enabled = true,
  }) : days = Set.unmodifiable(days) {
    if (startMinute < 0 ||
        startMinute >= 1440 ||
        endMinute < 0 ||
        endMinute >= 1440 ||
        startMinute == endMinute ||
        days.isEmpty ||
        days.any((d) => d < 1 || d > 7)) {
      throw ArgumentError(
        'Choose different start/end times and at least one day.',
      );
    }
  }
  final String id, name;
  final int startMinute, endMinute;
  final Set<int> days;
  final bool enabled;
  bool contains(DateTime now) {
    if (!enabled) return false;
    final minute = now.hour * 60 + now.minute;
    if (startMinute < endMinute) {
      return days.contains(now.weekday) &&
          minute >= startMinute &&
          minute < endMinute;
    }
    return (days.contains(now.weekday) && minute >= startMinute) ||
        (days.contains(now.subtract(const Duration(days: 1)).weekday) &&
            minute < endMinute);
  }

  BlockSchedule withEnabled(bool value) => BlockSchedule(
    id: id,
    name: name,
    startMinute: startMinute,
    endMinute: endMinute,
    days: days,
    enabled: value,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'startMinute': startMinute,
    'endMinute': endMinute,
    'days': days.toList()..sort(),
    'enabled': enabled,
  };
  factory BlockSchedule.fromJson(Map<String, dynamic> json) => BlockSchedule(
    id: json['id'] as String,
    name: json['name'] as String,
    startMinute: json['startMinute'] as int,
    endMinute: json['endMinute'] as int,
    days: (json['days'] as List).cast<int>().toSet(),
    enabled: json['enabled'] as bool? ?? true,
  );
}
