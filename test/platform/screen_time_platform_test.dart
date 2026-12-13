import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/focus_session.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/platform/screen_time_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(ScreenTimePlatform.channel, null);
  });

  test('ScreenTimePlatform parses native responses and caches platform', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(ScreenTimePlatform.channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'access' => {
          'platform': 'android',
          'usage': true,
          'blocking': true,
          'selectionCount': 2,
        },
        'apps' => [
          {'packageName': 'com.example.one', 'name': 'One'},
          {'packageName': '', 'name': 'Ignored'},
          'invalid-entry',
        ],
        'usage' => {
          'selectedMilliseconds': 60000,
          'totalMilliseconds': 120000,
        },
        _ => null,
      };
    });

    final platform = ScreenTimePlatform();
    final access = await platform.access();
    expect(access.platform, 'android');
    expect(access.usage, true);
    expect(access.blocking, true);
    expect(access.selectionCount, 2);

    final apps = await platform.apps();
    expect(apps.length, 1);
    expect(apps.single.packageName, 'com.example.one');

    final usage = await platform.usage({'com.example.one'});
    expect(usage['selectedMilliseconds'], 60000);

    final sessionEnd = DateTime(2026, 10, 7, 12, 25);
    await platform.configure(
      WellbeingProfile(
        session: FocusSession(
          startedAt: DateTime(2026, 10, 7, 12, 0),
          minutes: 25,
        ),
      ),
      health: 90,
      focusMinutes: 25,
    );
    await platform.setAppIcon('stillpoint');
    await platform.openPermission('usage');
    await platform.share('hello');
    await platform.completeBreak();
    await platform.reset();

    // access() was only called once because platform was cached before configure/setAppIcon.
    expect(calls.where((c) => c.method == 'access').length, 1);
    final configureCall = calls.singleWhere((c) => c.method == 'configure');
    final args = Map<String, dynamic>.from(configureCall.arguments as Map);
    expect(args['health'], 90);
    expect(args['focusMinutes'], 25);
    expect(args['focusEnd'], sessionEnd.millisecondsSinceEpoch);
    expect(calls.any((c) => c.method == 'appIcon' && c.arguments == 'stillpoint'), true);
    expect(calls.any((c) => c.method == 'permission' && c.arguments == 'usage'), true);
    expect(calls.any((c) => c.method == 'share' && c.arguments == 'hello'), true);
    expect(calls.any((c) => c.method == 'completeBreak'), true);
    expect(calls.any((c) => c.method == 'reset'), true);
  });

  test('ScreenTimePlatform skips Android-only setAppIcon on iOS and handles MissingPluginException', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(ScreenTimePlatform.channel, (call) async {
      calls.add(call);
      if (call.method == 'access') {
        return {'platform': 'ios', 'usage': true, 'blocking': true};
      }
      return null;
    });

    final iosPlatform = ScreenTimePlatform();
    await iosPlatform.setAppIcon('stillpoint');
    expect(calls.any((c) => c.method == 'appIcon'), false);

    // Unsupported/missing plugin handler returns safe defaults without throwing.
    messenger.setMockMethodCallHandler(ScreenTimePlatform.channel, null);
    final unsupported = ScreenTimePlatform();
    final access = await unsupported.access();
    expect(access.supported, false);
    expect(await unsupported.apps(), isEmpty);
    expect(await unsupported.usage({}), isEmpty);
    await unsupported.configure(WellbeingProfile(), health: 100, focusMinutes: 0);
    await unsupported.openPermission('usage');
    await unsupported.share('text');
    await unsupported.completeBreak();
    await unsupported.reset();
    await unsupported.setAppIcon('unscroll');
  });
}
