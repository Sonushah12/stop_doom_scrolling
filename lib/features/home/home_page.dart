import 'package:flutter/material.dart';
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
                  'B R A I N B L O O M',
                  style: TextStyle(
                    color: scheme.secondary,
                    fontSize: 12,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w800,
                  ),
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
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.spa_outlined,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Growth.mood(c.health),
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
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
                Companion(
                  health: c.health,
                  stage: c.stage,
                  reducedMotion: c.profile.reduceMotion,
                  size: 232,
                ),
                Text(
                  c.profile.creatureName,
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
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Semantics(
                  label: 'Daily wellbeing ${c.health} out of 100',
                  child: LinearProgressIndicator(
                    value: c.health / 100,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: (constraints.maxWidth - 12) / 2,
                  child: _Stat(
                    icon: Icons.timelapse_outlined,
                    value: minutesLabel(c.focusToday),
                    label: 'Time for yourself',
                  ),
                ),
                SizedBox(
                  width: (constraints.maxWidth - 12) / 2,
                  child: _Stat(
                    icon: Icons.shield_outlined,
                    value: '${c.intercepted}',
                    label: 'Mindful pauses',
                  ),
                ),
              ],
            ),
          ),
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
                        c.access.blocking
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
  const _Stat({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value, label;
  @override
  Widget build(BuildContext context) => BloomCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.secondary, size: 22),
        const SizedBox(height: 12),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(label),
      ],
    ),
  );
}
