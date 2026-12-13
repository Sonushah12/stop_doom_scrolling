import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stop_doom_scrolling/app/app.dart';
import 'package:stop_doom_scrolling/core/theme/app_theme.dart';
import 'package:stop_doom_scrolling/features/settings/settings_page.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';
import '../support/fakes.dart';

void main() {
  for (final sample in [
    (const Size(375, 812), 1.0, false),
    (const Size(375, 812), 2.0, false),
    (const Size(812, 375), 1.0, true),
    (const Size(1024, 768), 1.0, true),
  ]) {
    testWidgets('all main tabs render at ${sample.$1} text ${sample.$2}', (
      tester,
    ) async {
      tester.view.physicalSize = sample.$1;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = WellbeingController(
        MemoryStore(
          WellbeingProfile(
            onboarded: true,
            reduceMotion: true,
            lightTheme: sample.$3,
          ),
        ),
        FakePlatform(),
      );
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: sample.$1,
            textScaler: TextScaler.linear(sample.$2),
          ),
          child: BrainBloomApp(controller: c),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      for (final tab in ['Focus', 'Plans', 'Insights', 'Garden']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: tab);
      }
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });
  }
  testWidgets(
    'onboarding continues and explains estimated time without fake statistics',
    (tester) async {
      final c = WellbeingController(
        MemoryStore(WellbeingProfile(reduceMotion: true)),
        FakePlatform(),
      );
      await tester.pumpWidget(BrainBloomApp(controller: c));
      await tester.pump();
      await tester.tap(find.text('Let’s make some room'));
      await tester.pump();
      expect(find.text('A gentle starting point'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(find.text('a year, based on your estimate'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    },
  );
  testWidgets('settings restyles the companion and switches app icon', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 2400);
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
        home: SettingsPage(controller: c),
      ),
    );
    await tester.tap(find.text('Round'));
    await tester.pump();
    expect(c.profile.look.shape, 1);
    await tester.tap(find.text('Stillpoint'));
    await tester.pump();
    expect(native.appIcon, 'stillpoint');
    expect(c.profile.appIcon, 'stillpoint');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}
