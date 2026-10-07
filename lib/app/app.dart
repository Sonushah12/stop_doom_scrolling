import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/theme/app_theme.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';
import 'package:stop_doom_scrolling/features/onboarding/onboarding_page.dart';
import 'package:stop_doom_scrolling/app/app_shell.dart';

class BrainBloomApp extends StatefulWidget {
  const BrainBloomApp({super.key, required this.controller});
  final WellbeingController controller;
  @override
  State<BrainBloomApp> createState() => _BrainBloomAppState();
}

class _BrainBloomAppState extends State<BrainBloomApp>
    with WidgetsBindingObserver {
  late bool light = widget.controller.profile.lightTheme;
  late bool onboarded = widget.controller.profile.onboarded;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_rootChanges);
  }

  void _rootChanges() {
    final profile = widget.controller.profile;
    if (light != profile.lightTheme || onboarded != profile.onboarded) {
      setState(() {
        light = profile.lightTheme;
        onboarded = profile.onboarded;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.controller.refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_rootChanges);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BrainBloom',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(light: true),
    darkTheme: AppTheme.build(),
    themeMode: light ? ThemeMode.light : ThemeMode.dark,
    home: onboarded
        ? AppShell(controller: widget.controller)
        : OnboardingPage(controller: widget.controller),
  );
}
