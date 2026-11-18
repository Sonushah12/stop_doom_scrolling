import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/ads/ads.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';
import 'package:stop_doom_scrolling/features/home/home_page.dart';
import 'package:stop_doom_scrolling/features/focus/focus_page.dart';
import 'package:stop_doom_scrolling/features/schedules/schedules_page.dart';
import 'package:stop_doom_scrolling/features/insights/insights_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});
  final WellbeingController controller;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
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
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final c = widget.controller;
      final page = switch (index) {
        0 => HomePage(
          controller: c,
          startFocus: () => setState(() => index = 1),
          openPlans: () => setState(() => index = 2),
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
        child: KeyedSubtree(key: ValueKey(index), child: page),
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
                      onPressed: c.refresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => constraints.maxWidth >= 840
                      ? Row(
                          children: [
                            NavigationRail(
                              selectedIndex: index,
                              onDestinationSelected: (i) =>
                                  setState(() => index = i),
                              labelType: NavigationRailLabelType.all,
                              destinations: destinations
                                  .map(
                                    (d) => NavigationRailDestination(
                                      icon: d.icon,
                                      selectedIcon: d.selectedIcon,
                                      label: Text(d.label),
                                    ),
                                  )
                                  .toList(),
                            ),
                            Expanded(child: paged),
                          ],
                        )
                      : paged,
                ),
              ),
              // No ads while the user is in a focus session.
              if (index != 1) const BannerSlot(),
            ],
          ),
        ),
        bottomNavigationBar: MediaQuery.sizeOf(context).width < 840
            ? NavigationBar(
                selectedIndex: index,
                destinations: destinations,
                onDestinationSelected: (i) => setState(() => index = i),
              )
            : null,
      );
    },
  );
}
