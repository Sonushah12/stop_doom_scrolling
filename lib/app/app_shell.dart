import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/ads/ads.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/features/focus/focus_page.dart';
import 'package:stop_doom_scrolling/features/home/home_page.dart';
import 'package:stop_doom_scrolling/features/insights/insights_page.dart';
import 'package:stop_doom_scrolling/features/schedules/schedules_page.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});
  final WellbeingController controller;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with RestorationMixin {
  final RestorableInt _index = RestorableInt(0);

  static const destinations = [
    NavigationDestination(
      icon: Icon(Icons.spa_outlined),
      selectedIcon: Icon(Icons.spa),
      label: 'Garden',
    ),
    NavigationDestination(
      icon: Icon(Icons.timelapse_outlined),
      selectedIcon: Icon(Icons.timelapse),
      label: 'Focus',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month),
      label: 'Plans',
    ),
    NavigationDestination(
      icon: Icon(Icons.bar_chart_outlined),
      selectedIcon: Icon(Icons.bar_chart),
      label: 'Insights',
    ),
  ];

  static const _railDestinations = [
    NavigationRailDestination(
      icon: Icon(Icons.spa_outlined),
      selectedIcon: Icon(Icons.spa),
      label: Text('Garden'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.timelapse_outlined),
      selectedIcon: Icon(Icons.timelapse),
      label: Text('Focus'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month),
      label: Text('Plans'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.bar_chart_outlined),
      selectedIcon: Icon(Icons.bar_chart),
      label: Text('Insights'),
    ),
  ];

  @override
  String? get restorationId => 'app_shell';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_index, 'tab_index');
  }

  @override
  void dispose() {
    _index.dispose();
    super.dispose();
  }

  void _selectTab(int next) {
    if (_index.value == next) return;
    setState(() => _index.value = next);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 840;
      return ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final c = widget.controller;
          final current = _index.value.clamp(0, destinations.length - 1);
          final page = switch (current) {
            0 => HomePage(
              controller: c,
              startFocus: () => _selectTab(1),
              openPlans: () => _selectTab(2),
            ),
            1 => FocusPage(controller: c),
            2 => SchedulesPage(controller: c),
            _ => InsightsPage(controller: c),
          };
          final paged = AnimatedSwitcher(
            duration: motionFor(context, c.profile.reduceMotion, 220),
            switchInCurve: Curves.easeOut,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, .015),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(key: ValueKey(current), child: page),
          );
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  if (c.error != null)
                    MaterialBanner(
                      content: Text(c.error!),
                      actions: [
                        TextButton(
                          onPressed: c.clearError,
                          child: const Text('Dismiss'),
                        ),
                        TextButton(
                          onPressed: c.loading ? null : c.refresh,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  Expanded(
                    child: wide
                        ? Row(
                            children: [
                              NavigationRail(
                                selectedIndex: current,
                                onDestinationSelected: _selectTab,
                                labelType: NavigationRailLabelType.all,
                                destinations: _railDestinations,
                              ),
                              Expanded(child: paged),
                            ],
                          )
                        : paged,
                  ),
                  // No ads on the Focus tab or while a focus session is active.
                  if (current != 1 && c.profile.session == null)
                    const BannerSlot(),
                ],
              ),
            ),
            bottomNavigationBar: wide
                ? null
                : NavigationBar(
                    selectedIndex: current,
                    destinations: destinations,
                    onDestinationSelected: _selectTab,
                  ),
          );
        },
      );
    },
  );
}
