import 'package:stop_doom_scrolling/features/focus/mindful_break_page.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/core/widgets/companion.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class FocusPage extends StatefulWidget {
  const FocusPage({super.key, required this.controller});
  final WellbeingController controller;
  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> with WidgetsBindingObserver {
  int duration = 25;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_watchSession);
    _watchSession();
  }

  @override
  void didUpdateWidget(FocusPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_watchSession);
      widget.controller.addListener(_watchSession);
      _watchSession();
    }
  }

  void _watchSession() {
    if (widget.controller.profile.session == null) {
      timer?.cancel();
      timer = null;
    } else {
      timer ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _watchSession();
      _tick();
    } else {
      timer?.cancel();
      timer = null;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    widget.controller.removeListener(_watchSession);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final session = c.profile.session;
    final remaining =
        session?.remaining(c.now()) ?? Duration(minutes: duration);
    final totalSeconds = (session?.minutes ?? duration) * 60;
    final displaySeconds = session == null
        ? duration * 60
        : (remaining.inMilliseconds / 1000).ceil().clamp(0, totalSeconds);
    final progress = session == null
        ? 1.0
        : (totalSeconds > 0
              ? (remaining.inMilliseconds / (totalSeconds * 1000)).clamp(
                  0.0,
                  1.0,
                )
              : 0.0);
    final label =
        '${(displaySeconds ~/ 60).toString().padLeft(2, '0')}:${(displaySeconds % 60).toString().padLeft(2, '0')}';
    return ContentPage(
      children: [
        PageHeading(
          session == null ? 'Find your focus.' : 'A little room for you.',
          session == null
              ? 'One thing at a time is enough.'
              : '${c.profile.creatureName} is growing while you focus.',
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: ExcludeSemantics(
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 5,
                            strokeCap: StrokeCap.round,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.surfaceContainer,
                          ),
                        ),
                      ),
                    ),
                    Companion(
                      size: constraints.maxWidth * 0.74,
                      health: c.health,
                      stage: c.stage,
                      sleeping: session != null,
                      reducedMotion: c.profile.reduceMotion,
                      look: c.profile.look,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          label: session == null
              ? 'Focus duration $label'
              : 'Focus time remaining $label',
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: 52,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          session == null ? 'MINUTES TO YOURSELF' : 'STAY WITH THIS MOMENT',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.secondary,
            letterSpacing: 2,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 28),
        if (session == null) ...[
          Center(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [15, 25, 45, 60]
                  .map(
                    (m) => ChoiceChip(
                      label: Text('${m}m'),
                      selected: duration == m,
                      onSelected: (_) => setState(() => duration = m),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () async {
              final result = await showDialog<int>(
                context: context,
                builder: (context) => _DurationDialog(initial: duration),
              );
              if (result != null && mounted) setState(() => duration = result);
            },
            child: const Text('Choose a different duration'),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: c.saving
                ? null
                : () => runAction(context, () async {
                    await c.startFocus(duration);
                    HapticFeedback.lightImpact();
                  }),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Begin focus'),
          ),
        ] else ...[
          BloomCard(
            child: Text(
              c.access.blocking && c.profile.blockedApps.isNotEmpty
                  ? 'Your chosen apps are paused. The timer continues even when you close Unscroll.'
                  : 'The timer keeps going in the background. Enable blocking and choose apps in Settings to protect this session.',
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: c.saving
                ? null
                : () async {
                    if (await confirm(
                          context,
                          title: 'End this session?',
                          message:
                              'It’s okay to start again. This unfinished session won’t count toward your growth.',
                          action: 'End session',
                        ) &&
                        context.mounted) {
                      await runAction(context, c.cancelFocus);
                    }
                  },
            child: const Text('End session early'),
          ),
        ],
        const SizedBox(height: 20),
        if (session == null)
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => MindfulBreakPage(controller: c),
              ),
            ),
            icon: const Icon(Icons.air_rounded),
            label: const Text('Take a mindful minute'),
          ),
        Text(
          '${minutesLabel(c.focusToday)} focused today · goal ${c.profile.dailyGoal}m',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _DurationDialog extends StatefulWidget {
  const _DurationDialog({required this.initial});
  final int initial;
  @override
  State<_DurationDialog> createState() => _DurationDialogState();
}

class _DurationDialogState extends State<_DurationDialog> {
  late double minutes = widget.initial.toDouble().clamp(1.0, 120.0);
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Your focus, your pace'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${minutes.round()} minutes'),
        Slider(
          value: minutes,
          min: 1,
          max: 120,
          divisions: 119,
          label: '${minutes.round()} min',
          onChanged: (v) => setState(() => minutes = v),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, minutes.round()),
        child: const Text('Set duration'),
      ),
    ],
  );
}
