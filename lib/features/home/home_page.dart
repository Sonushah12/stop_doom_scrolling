import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/ads/ads.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/core/widgets/companion.dart';
import 'package:stop_doom_scrolling/features/collection/collection_page.dart';
import 'package:stop_doom_scrolling/features/settings/settings_page.dart';
import 'package:stop_doom_scrolling/features/apps/app_selection.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/growth.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.controller,
    required this.startFocus,
    required this.openPlans,
  });
  final WellbeingController controller;
  final VoidCallback startFocus, openPlans;
  @override
  Widget build(BuildContext context) {
    final c = controller;
    final scheme = Theme.of(context).colorScheme;
    final activePlans = c.profile.schedules.where((s) => s.enabled).toList();
    return RefreshIndicator(
      onRefresh: c.refresh,
      child: ContentPage(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'UNSCROLL',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(letterSpacing: 2.4),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsPage(controller: c),
                  ),
                ),
                tooltip: 'Settings',
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          const PageHeading(
            'Room to bloom.',
            'A little less noise. A little more you.',
          ),
          BloomCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Live signal only while thriving.
                          AnimatedContainer(
                            duration: motionFor(
                              context,
                              c.profile.reduceMotion,
                              120,
                            ),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.health >= 85
                                  ? scheme.tertiary
                                  : scheme.outline,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            Growth.mood(c.health),
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_fire_department_outlined,
                            color: scheme.secondary,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Flexible(child: Text('${c.streak} day streak')),
                        ],
                      ),
                    ],
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Companion(
                    health: c.health,
                    stage: c.stage,
                    reducedMotion: c.profile.reduceMotion,
                    look: c.profile.look,
                    size: 232,
                  ),
                ),
                Text(
                  c.profile.creatureName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  c.health >= 65
                      ? 'Growing at your own pace.'
                      : 'A little rest goes a long way.',
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(child: Text('Daily wellbeing')),
                    const SizedBox(width: 12),
                    Text(
                      '${c.health}/100',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 14,
                        letterSpacing: 0,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Semantics(
                  label: 'Daily wellbeing ${c.health} out of 100',
                  child: ExcludeSemantics(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: c.health / 100),
                      duration: motionFor(context, c.profile.reduceMotion, 600),
                      curve: Curves.easeOut,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final stack =
                  constraints.maxWidth < 300 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.5;
              final first = _Stat(
                icon: Icons.timelapse_outlined,
                value: minutesLabel(c.focusToday),
                label: 'Time for yourself',
                reduceMotion: c.profile.reduceMotion,
              );
              final second = _Stat(
                icon: Icons.shield_outlined,
                value: '${c.intercepted}',
                label: 'Mindful pauses',
                reduceMotion: c.profile.reduceMotion,
              );
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [first, const SizedBox(height: 12), second],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: first),
                    const SizedBox(width: 12),
                    Expanded(child: second),
                  ],
                ),
              );
            },
          ),
          _BoostCard(controller: c),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: startFocus,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(
              c.profile.session != null
                  ? 'Return to focus'
                  : 'Start a focus session',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'One small session is a great place to start.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          BloomCard(
            onTap: openPlans,
            child: Row(
              children: [
                Icon(Icons.nights_stay_outlined, color: scheme.secondary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activePlans.isEmpty
                            ? 'Build a gentler routine'
                            : '${activePlans.length} routines ready',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        activePlans.isEmpty
                            ? 'Make space for sleep, study or work.'
                            : 'Your chosen apps pause automatically.',
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 12),
          BloomCard(
            onTap: () => chooseApps(context, c),
            child: Row(
              children: [
                Icon(Icons.apps_outlined, color: scheme.primary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${c.selectedCount} apps in your quiet zone',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        c.selectedCount == 0
                            ? 'Tap to choose apps to pause'
                            : c.access.blocking
                            ? (c.protecting
                                  ? 'Protection is active'
                                  : 'Waiting for your next focus or routine')
                            : 'Enable mindful blocking in Settings',
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => CollectionPage(controller: c),
              ),
            ),
            icon: const Icon(Icons.local_florist_outlined),
            label: const Text('Visit your collection'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    required this.reduceMotion,
  });
  final IconData icon;
  final String value, label;
  final bool reduceMotion;
  @override
  Widget build(BuildContext context) => BloomCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.secondary, size: 22),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: motionFor(context, reduceMotion, 120),
          child: Text(
            value,
            key: ValueKey(value),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 22,
              letterSpacing: 0,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label),
      ],
    ),
  );
}

/// Rewarded ad: +10 companion health for the rest of today. Hidden without ads.
class _BoostCard extends StatefulWidget {
  const _BoostCard({required this.controller});
  final WellbeingController controller;
  @override
  State<_BoostCard> createState() => _BoostCardState();
}

class _BoostCardState extends State<_BoostCard> {
  bool watching = false;
  Future<void> _watch() async {
    setState(() => watching = true);
    var earned = false;
    try {
      earned = await Ads.showRewarded();
    } catch (_) {
      earned = false;
    } finally {
      if (mounted) setState(() => watching = false);
    }
    if (!mounted) return;
    if (earned) {
      await runAction(context, widget.controller.claimBoost);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No reward this time. Try again later.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Ads.ready,
    builder: (context, ready, _) {
      if (!ready) return const SizedBox.shrink();
      final c = widget.controller;
      final scheme = Theme.of(context).colorScheme;
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: BloomCard(
          child: Row(
            children: [
              Icon(
                c.boostedToday ? Icons.bolt : Icons.bolt_outlined,
                color: c.boostedToday ? scheme.tertiary : scheme.secondary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.boostedToday
                          ? '${c.profile.creatureName} is boosted today'
                          : 'Give ${c.profile.creatureName} a boost',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      c.boostedToday
                          ? '+${Growth.boost} wellbeing until midnight.'
                          : 'Watch a short ad for +${Growth.boost} wellbeing today.',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (!c.boostedToday)
                OutlinedButton(
                  onPressed: watching || c.saving ? null : _watch,
                  child: watching
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Watch'),
                ),
            ],
          ),
        ),
      );
    },
  );
}
