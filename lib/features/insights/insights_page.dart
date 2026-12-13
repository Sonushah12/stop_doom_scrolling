import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/ads/ads.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/growth.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key, required this.controller});
  final WellbeingController controller;
  @override
  Widget build(BuildContext context) {
    final c = controller;
    final today = c.now();
    final dates = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day - 6 + i),
    );
    final focus = dates
        .map((d) => Growth.focusOn(c.profile.history, d))
        .toList();
    final distraction = dates
        .map(
          (d) => c.week
              .where((w) => Growth.sameDay(d, w.date))
              .fold(0, (sum, w) => sum + w.minutes),
        )
        .toList();
    final maxMinutes = math.max(
      30,
      [...focus, ...distraction].fold(0, math.max),
    );
    return RefreshIndicator(
      onRefresh: c.refresh,
      child: ContentPage(
        children: [
          PageHeading(
            'Your small wins.',
            'Progress, not perfection.',
            action: IconButton(
              tooltip: 'Refresh insights',
              onPressed: c.loading ? null : c.refresh,
              icon: const Icon(Icons.refresh),
            ),
          ),
          BloomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This week, you chose you.',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Text(
                  minutesLabel(focus.fold(0, (sum, m) => sum + m)),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const Text('completed focus time · seven days'),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (int i = 0; i < 7; i++)
                      Expanded(
                        child: Semantics(
                          label:
                              '${MaterialLocalizations.of(context).formatShortDate(dates[i])}: ${focus[i]} focus minutes, ${distraction[i]} minutes on selected apps',
                          child: ExcludeSemantics(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    height: 112,
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Flexible(
                                            child: Container(
                                              width: 14,
                                              height: math.max(
                                                4,
                                                focus[i] / maxMinutes * 110,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 3),
                                          Flexible(
                                            child: Container(
                                              width: 14,
                                              height: math.max(
                                                4,
                                                distraction[i] /
                                                    maxMinutes *
                                                    110,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.secondary,
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    [
                                      'M',
                                      'T',
                                      'W',
                                      'T',
                                      'F',
                                      'S',
                                      'S',
                                    ][dates[i].weekday - 1],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _Legend('Focus', Theme.of(context).colorScheme.primary),
                    _Legend(
                      'Selected apps',
                      Theme.of(context).colorScheme.secondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!c.access.usage)
            const BloomCard(
              child: Text(
                'Enable usage access in Settings for real screen-time insights. The focus totals above are recorded by Unscroll. No sample data is shown.',
              ),
            ),
          if (c.access.usage) ...[
            BloomCard(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stack =
                      constraints.maxWidth < 300 ||
                      MediaQuery.textScalerOf(context).scale(1) > 1.5;
                  final selected = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Your selected apps today'),
                      Text(
                        minutesLabel(c.distractionMinutes),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  );
                  final total = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('All measured apps today'),
                      Text(
                        minutesLabel(c.totalMinutes),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  );
                  if (stack) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [selected, const SizedBox(height: 16), total],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: selected),
                      const SizedBox(width: 16),
                      Expanded(child: total),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Where your time went',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (c.topApps.isEmpty)
              const BloomCard(
                child: Text(
                  'No usage recorded yet. Check back after using your phone.',
                ),
              ),
            for (final app in c.topApps.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: BloomCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          app.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(minutesLabel(app.minutes)),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => runAction(
              context,
              () => c.platform.share(
                'My Unscroll week: ${minutesLabel(focus.fold(0, (s, m) => s + m))} focused, ${c.streak}-day streak. A little less scrolling. A little more living.',
              ),
            ),
            icon: const Icon(Icons.ios_share_outlined),
            label: const Text('Share my small wins'),
          ),
          const NativeSlot(),
          const SizedBox(height: 24),
          Text(
            'Recent focus sessions',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (c.profile.history.isEmpty)
            const Text(
              'Your first session is a fresh start. Find your focus to begin.',
            ),
          for (final record in c.profile.history.reversed.take(5))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle_outline),
              title: Text('${record.minutes} mindful minutes'),
              subtitle: Text(
                MaterialLocalizations.of(
                  context,
                ).formatMediumDate(record.endedAt),
              ),
            ),
          const SizedBox(height: 16),
          const Text(
            'Usage is measured from Android foreground events and may vary from system screen-time reports. Focus time is completed session time, not a claim about time saved.',
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.label, this.color);
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 8),
      Flexible(child: Text(label)),
    ],
  );
}
