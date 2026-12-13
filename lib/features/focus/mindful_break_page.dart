import 'dart:async';
import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/core/widgets/companion.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class MindfulBreakPage extends StatefulWidget {
  const MindfulBreakPage({super.key, required this.controller});
  final WellbeingController controller;
  @override
  State<MindfulBreakPage> createState() => _MindfulBreakPageState();
}

class _MindfulBreakPageState extends State<MindfulBreakPage>
    with WidgetsBindingObserver {
  int elapsed = 0;
  bool running = false, completed = false, saving = false;
  String exercise = 'Breathe';
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      timer?.cancel();
      timer = null;
      if (mounted) setState(() => running = false);
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void start() {
    if (running || completed) return;
    timer?.cancel();
    setState(() => running = true);
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        elapsed++;
        if (elapsed >= 60) {
          completed = true;
          running = false;
          timer?.cancel();
          timer = null;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('A mindful minute')),
    body: SafeArea(
      child: ContentPage(
        children: [
          const PageHeading(
            'Come back to yourself.',
            'Sixty seconds. No scrolling required.',
          ),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Companion(
                size: 240,
                health: widget.controller.health,
                stage: widget.controller.stage,
                reducedMotion: widget.controller.profile.reduceMotion,
                look: widget.controller.profile.look,
              ),
            ),
          ),
          Center(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Breathe', 'Stretch', 'Reflect']
                  .map(
                    (label) => ChoiceChip(
                      label: Text(label),
                      selected: exercise == label,
                      onSelected: running || completed
                          ? null
                          : (_) => setState(() => exercise = label),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 24),
          BloomCard(
            child: Column(
              children: [
                Text(
                  completed
                      ? 'A little more space.'
                      : exercise == 'Breathe'
                      ? (elapsed % 8 < 4
                            ? 'Breathe in gently.'
                            : 'Breathe out slowly.')
                      : exercise == 'Stretch'
                      ? 'Relax your shoulders. Unclench your jaw. Look at something far away.'
                      : 'What is one small thing you want to make room for today?',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  completed
                      ? 'You chose a moment for yourself.'
                      : '${60 - elapsed} seconds',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Semantics(
                  label: completed
                      ? 'Mindful minute complete'
                      : '${60 - elapsed} seconds remaining',
                  child: ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: (elapsed / 60).clamp(0.0, 1.0),
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: running || saving
                ? null
                : completed
                ? () async {
                    setState(() => saving = true);
                    try {
                      await widget.controller.platform.completeBreak();
                      await widget.controller.refresh();
                      if (context.mounted) Navigator.pop(context);
                    } catch (_) {
                      if (!mounted) return;
                      setState(() => saving = false);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Could not save your mindful minute. Please try again.',
                            ),
                          ),
                        );
                      }
                    }
                  }
                : start,
            child: Text(
              completed
                  ? 'Back to my day'
                  : elapsed > 0
                  ? 'Continue my minute'
                  : 'Begin my minute',
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'The minute pauses when you leave this screen. Go at your own pace.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
