import 'package:flutter_test/flutter_test.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/schedule.dart';

void main() {
  test('overnight Monday routine remains active Tuesday morning only', () {
    final rule = BlockSchedule(
      id: '1',
      name: 'Sleep',
      startMinute: 1320,
      endMinute: 420,
      days: {1},
    );
    expect(rule.contains(DateTime(2026, 10, 5, 22)), true);
    expect(rule.contains(DateTime(2026, 10, 6, 6, 59)), true);
    expect(rule.contains(DateTime(2026, 10, 6, 7)), false);
    expect(rule.contains(DateTime(2026, 10, 6, 22)), false);
    expect(rule.contains(DateTime(2026, 10, 5, 6)), false);
  });
  test('Sunday wrap and disabled rules', () {
    final rule = BlockSchedule(
      id: '1',
      name: 'Sleep',
      startMinute: 1320,
      endMinute: 420,
      days: {7},
    );
    expect(rule.contains(DateTime(2026, 10, 5, 6)), true);
    expect(rule.withEnabled(false).contains(DateTime(2026, 10, 5, 6)), false);
  });
  test('same-day end is exclusive and invalid rules are rejected', () {
    final rule = BlockSchedule(
      id: '1',
      name: 'Work',
      startMinute: 540,
      endMinute: 1020,
      days: {1},
    );
    expect(rule.contains(DateTime(2026, 10, 5, 9)), true);
    expect(rule.contains(DateTime(2026, 10, 5, 17)), false);
    expect(
      () => BlockSchedule(
        id: '1',
        name: 'Work',
        startMinute: 540,
        endMinute: 540,
        days: {1},
      ),
      throwsArgumentError,
    );
    expect(
      () => BlockSchedule(
        id: '1',
        name: 'Work',
        startMinute: 540,
        endMinute: 600,
        days: {},
      ),
      throwsArgumentError,
    );
  });
}
