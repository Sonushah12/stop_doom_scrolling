import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stop_doom_scrolling/app/app_shell.dart';
import 'package:stop_doom_scrolling/core/theme/app_theme.dart';
import 'package:stop_doom_scrolling/features/onboarding/onboarding_page.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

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

  @override
  void didUpdateWidget(BrainBloomApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_rootChanges);
      widget.controller.addListener(_rootChanges);
      light = widget.controller.profile.lightTheme;
      onboarded = widget.controller.profile.onboarded;
    }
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
  Widget build(BuildContext context) {
    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
      statusBarBrightness: light ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: light
          ? const Color(0xFFF7F7F5)
          : BloomColors.ground,
      systemNavigationBarIconBrightness: light
          ? Brightness.dark
          : Brightness.light,
    );
    return MaterialApp(
      title: 'Unscroll',
      restorationScopeId: 'app',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(light: true),
      darkTheme: AppTheme.build(),
      themeMode: light ? ThemeMode.light : ThemeMode.dark,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay,
        child: child ?? const SizedBox.shrink(),
      ),
      home: onboarded
          ? AppShell(controller: widget.controller)
          : OnboardingPage(controller: widget.controller),
    );
  }
}
