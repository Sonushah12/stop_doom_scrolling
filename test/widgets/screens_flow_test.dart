import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stop_doom_scrolling/app/app.dart';
import 'package:stop_doom_scrolling/app/app_shell.dart';
import 'package:stop_doom_scrolling/core/theme/app_theme.dart';
import 'package:stop_doom_scrolling/features/apps/apps_page.dart';
import 'package:stop_doom_scrolling/features/collection/collection_page.dart';
import 'package:stop_doom_scrolling/features/focus/focus_page.dart';
import 'package:stop_doom_scrolling/features/focus/mindful_break_page.dart';
import 'package:stop_doom_scrolling/features/insights/insights_page.dart';
import 'package:stop_doom_scrolling/features/schedules/schedules_page.dart';
import 'package:stop_doom_scrolling/features/settings/settings_page.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/focus_session.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/schedule.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/usage.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';
import '../support/fakes.dart';

void main() {
  testWidgets('OnboardingPage completes all 6 steps and enters garden', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final native = FakePlatform();
    final c = WellbeingController(
      MemoryStore(WellbeingProfile(reduceMotion: true)),
      native,
    );
    await c.refresh();

    await tester.pumpWidget(BrainBloomApp(controller: c));
    await tester.pump();

    // Step 0 -> 1
    await tester.tap(find.text('Let’s make some room'));
    await tester.pump();
    expect(find.text('A gentle starting point'), findsOneWidget);

    // Step 1 -> 2
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Little minutes add up'), findsOneWidget);

    // Step 2 -> 3
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Meet your little bloom'), findsOneWidget);

    // Empty name validation blocks advancing
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(find.text('Give your companion a name'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Meet your little bloom'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Sprout');
    await tester.pump();

    // Step 3 -> 4 (Permissions)
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Your phone. Your choice.'), findsOneWidget);
    await tester.tap(find.text('Manage').first);
    await tester.pump();
    expect(native.openedPermissions, contains('usage'));

    // Step 4 -> 5 (App selection)
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Make room to bloom'), findsOneWidget);

    await tester.tap(find.text('Enter my garden'));
    await tester.pumpAndSettle();

    expect(c.profile.onboarded, true);
    expect(c.profile.creatureName, 'Sprout');
    expect(find.text('Room to bloom.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('HomePage navigates to CollectionPage and SettingsPage', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final c = WellbeingController(
      MemoryStore(
        WellbeingProfile(
          onboarded: true,
          reduceMotion: true,
          history: [
            FocusRecord(
              id: 'r1',
              endedAt: DateTime.now(),
              minutes: 45,
            ),
          ],
        ),
      ),
      FakePlatform(),
    );
    await c.refresh();

    await tester.pumpWidget(BrainBloomApp(controller: c));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Visit your collection'),
      200,
    );
    await tester.tap(find.text('Visit your collection'));
    await tester.pumpAndSettle();

    expect(find.byType(CollectionPage), findsOneWidget);
    expect(find.text('First sprout'), findsOneWidget);
    expect(find.text('Unlocked · a little win'), findsNWidgets(2));
    expect(find.text('Unlock at 120 focused minutes'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.byTooltip('Settings'), -200);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('AppShell shows error banner with Dismiss and Retry actions', (
    tester,
  ) async {
    final native = FakePlatform()..usageFail = true;
    final c = WellbeingController(
      MemoryStore(WellbeingProfile(onboarded: true, reduceMotion: true)),
      native,
    );
    await c.refresh();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: AppShell(controller: c),
      ),
    );
    await tester.pump();

    expect(find.byType(MaterialBanner), findsOneWidget);
    await tester.tap(find.text('Dismiss'));
    await tester.pump();
    expect(find.byType(MaterialBanner), findsNothing);

    await c.refresh();
    await tester.pump();
    expect(find.byType(MaterialBanner), findsOneWidget);

    native.usageFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialBanner), findsNothing);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('FocusPage starts session, opens custom duration dialog, and cancels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var clock = DateTime(2026, 10, 7, 12, 0);
    final c = WellbeingController(
      MemoryStore(WellbeingProfile(onboarded: true, reduceMotion: true)),
      FakePlatform(),
      clock: () => clock,
    );
    await c.refresh();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(
          body: ListenableBuilder(
            listenable: c,
            builder: (context, _) => FocusPage(controller: c),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('45m'));
    await tester.pump();
    expect(find.text('45:00'), findsOneWidget);

    await tester.tap(find.text('Choose a different duration'));
    await tester.pumpAndSettle();
    expect(find.text('Your focus, your pace'), findsOneWidget);
    await tester.tap(find.text('Set duration'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Begin focus'), 200);
    await tester.tap(find.text('Begin focus'));
    await tester.pump();

    expect(c.profile.session, isNotNull);
    expect(find.text('End session early'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('End session early'), 200);
    await tester.tap(find.text('End session early'));
    await tester.pumpAndSettle();
    expect(find.text('End this session?'), findsOneWidget);
    await tester.tap(find.text('End session'));
    await tester.pumpAndSettle();

    expect(c.profile.session, isNull);
    expect(c.profile.history, isEmpty);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('MindfulBreakPage switches exercises, completes 60s, and records break', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final native = FakePlatform();
    final c = WellbeingController(
      MemoryStore(WellbeingProfile(onboarded: true, reduceMotion: true)),
      native,
    );
    await c.refresh();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => MindfulBreakPage(controller: c),
                  ),
                ),
                child: const Text('Open break'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open break'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Stretch'));
    await tester.pump();
    expect(
      find.text(
        'Relax your shoulders. Unclench your jaw. Look at something far away.',
      ),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(find.text('Begin my minute'), 200);
    await tester.tap(find.text('Begin my minute'));
    await tester.pump();

    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }

    expect(find.text('A little more space.'), findsOneWidget);
    await tester.tap(find.text('Back to my day'));
    await tester.pumpAndSettle();

    expect(native.completeBreakCount, 1);
    expect(find.text('Open break'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('AppsPage filters, clears, retries on error, and saves selection', (
    tester,
  ) async {
    final native = FakePlatform()
      ..appsFail = true
      ..appsResult = const [
        InstalledApp(packageName: 'com.social.one', name: 'Chatter'),
        InstalledApp(packageName: 'com.video.two', name: 'Clips'),
      ];
    final c = WellbeingController(
      MemoryStore(WellbeingProfile(onboarded: true, blockedApps: {'com.social.one'})),
      native,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: AppsPage(controller: c),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);
    native.appsFail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Chatter'), findsOneWidget);
    expect(find.text('Clips'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Cli');
    await tester.pump();
    expect(find.text('Chatter'), findsNothing);
    expect(find.text('Clips'), findsOneWidget);

    await tester.tap(find.text('Clips'));
    await tester.pump();

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('Chatter'), findsOneWidget);

    await tester.tap(find.text('Save 2 apps'));
    await tester.pumpAndSettle();

    expect(c.profile.blockedApps, {'com.social.one', 'com.video.two'});
    c.dispose();
  });

  testWidgets('SchedulesPage creates, validates, toggles, and deletes routines', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final c = WellbeingController(
      MemoryStore(WellbeingProfile(onboarded: true, reduceMotion: true)),
      FakePlatform(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(
          body: ListenableBuilder(
            listenable: c,
            builder: (context, _) => SchedulesPage(controller: c),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.text('Some moments deserve your full attention.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Create a routine'));
    await tester.pumpAndSettle();

    // Validation on empty name
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save routine'));
    await tester.pump();
    expect(
      find.text(
        'Add a name, at least one day, and different start/end times.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'Deep work');
    await tester.tap(find.text('Save routine'));
    await tester.pumpAndSettle();

    expect(c.profile.schedules.length, 1);
    expect(c.profile.schedules.single.name, 'Deep work');
    expect(find.text('Deep work'), findsOneWidget);

    // Toggle off
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.profile.schedules.single.enabled, false);

    // Delete routine
    await tester.tap(find.byTooltip('Delete Deep work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(c.profile.schedules, isEmpty);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('InsightsPage renders measured usage, top apps, history, and shares summary', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final clock = DateTime(2026, 10, 7, 12);
    final native = FakePlatform()
      ..usageResult = {
        'selectedMilliseconds': 1200000,
        'totalMilliseconds': 2400000,
        'apps': [
          {'packageName': 'com.social', 'name': 'SocialApp', 'milliseconds': 1200000},
        ],
        'days': [
          {'date': clock.millisecondsSinceEpoch, 'milliseconds': 1200000},
        ],
      };
    final c = WellbeingController(
      MemoryStore(
        WellbeingProfile(
          onboarded: true,
          reduceMotion: true,
          history: [
            FocusRecord(id: 'f1', endedAt: clock, minutes: 25),
          ],
        ),
      ),
      native,
      clock: () => clock,
    );
    await c.refresh();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(body: InsightsPage(controller: c)),
      ),
    );
    await tester.pump();

    expect(find.text('Your selected apps today'), findsOneWidget);
    expect(find.text('SocialApp'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Share my small wins'), 200);
    await tester.ensureVisible(find.text('Share my small wins'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share my small wins'));
    await tester.pump();

    expect(native.sharedTexts.single, contains('25m focused'));

    await tester.scrollUntilVisible(find.text('25 mindful minutes'), 200);
    expect(find.text('25 mindful minutes'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('SettingsPage updates name, goal, strict mode, and resets garden', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final native = FakePlatform();
    final c = WellbeingController(
      MemoryStore(
        WellbeingProfile(
          onboarded: true,
          reduceMotion: true,
          schedules: [
            BlockSchedule(
              id: 's1',
              name: 'Sleep',
              startMinute: 1320,
              endMinute: 420,
              days: {1},
            ),
          ],
        ),
      ),
      native,
    );
    await c.refresh();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: SettingsPage(controller: c),
      ),
    );
    await tester.pump();

    // Enable strict mode via confirmation dialog (top section)
    await tester.scrollUntilVisible(find.text('Strict mode'), 200);
    await tester.tap(find.text('Strict mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enable strict mode'));
    await tester.pumpAndSettle();
    expect(c.profile.strict, true);

    // Update companion name (middle section)
    await tester.scrollUntilVisible(find.text('Companion name'), 200);
    await tester.tap(find.text('Companion name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Willow');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(c.profile.creatureName, 'Willow');

    // Update daily focus goal
    await tester.scrollUntilVisible(find.text('Daily focus goal'), 200);
    await tester.tap(find.text('Daily focus goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 minutes'));
    await tester.pumpAndSettle();
    expect(c.profile.dailyGoal, 30);

    // Export data
    await tester.scrollUntilVisible(find.text('Export my data'), 200);
    await tester.tap(find.text('Export my data'));
    await tester.pump();
    expect(native.sharedTexts.single, contains('"creatureName": "Willow"'));

    // Reset garden
    await tester.scrollUntilVisible(find.text('Reset my garden'), 200);
    await tester.tap(find.text('Reset my garden'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset everything'));
    await tester.pumpAndSettle();
    expect(native.resetCount, 1);
    expect(c.profile.onboarded, false);
    expect(c.profile.schedules, isEmpty);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}
