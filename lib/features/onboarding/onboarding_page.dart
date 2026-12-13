import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/core/widgets/companion.dart';
import 'package:stop_doom_scrolling/features/apps/app_selection.dart';
import 'package:stop_doom_scrolling/features/settings/permissions_card.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.controller});
  final WellbeingController controller;
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int step = 0, hours = 4;
  bool saving = false;
  final name = TextEditingController(text: 'Bloom');
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (step == 3 && name.text.trim().isEmpty) {
      setState(() {});
      return;
    }
    if (step < 5) {
      setState(() => step++);
      return;
    }
    setState(() => saving = true);
    try {
      await widget.controller.update(
        widget.controller.profile.copyWith(
          onboarded: true,
          creatureName: name.text.trim().isEmpty ? 'Bloom' : name.text.trim(),
          estimatedHours: hours,
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save setup. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return PopScope(
      canPop: step == 0 && !saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && step > 0 && !saving) {
          setState(() => step--);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 24, 0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: step > 0 && !saving
                              ? () => setState(() => step--)
                              : null,
                          tooltip: 'Previous step',
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Semantics(
                            label: 'Step ${step + 1} of 6',
                            child: ExcludeSemantics(
                              child: LinearProgressIndicator(
                                value: (step + 1) / 6,
                                minHeight: 4,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text('${step + 1} / 6'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'U N S C R O L L',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 20),
                          switch (step) {
                            0 => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Less scrolling.\nMore living.',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.displaySmall,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Make a little room for what matters. Your companion grows with every mindful minute.',
                                  style: TextStyle(fontSize: 17, height: 1.5),
                                ),
                                Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Companion(
                                      size: 280,
                                      reducedMotion: c.profile.reduceMotion,
                                    ),
                                  ),
                                ),
                                const BloomCard(
                                  child: Row(
                                    children: [
                                      Icon(Icons.lock_outline),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'No account. Your data stays with you.',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            1 => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PageHeading(
                                  'A gentle starting point',
                                  'About how much time do you spend scrolling each day?',
                                ),
                                Center(
                                  child: Text(
                                    '$hours hours',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.displaySmall,
                                  ),
                                ),
                                Slider(
                                  value: hours.toDouble(),
                                  min: 1,
                                  max: 12,
                                  divisions: 11,
                                  label: '$hours hours',
                                  onChanged: (value) =>
                                      setState(() => hours = value.round()),
                                ),
                                const Text(
                                  'An estimate is enough. No judgment — just awareness.',
                                ),
                                const SizedBox(height: 24),
                                Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Companion(
                                      size: 220,
                                      reducedMotion: c.profile.reduceMotion,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            2 => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PageHeading(
                                  'Little minutes add up',
                                  'Imagine what a little less scrolling could make space for.',
                                ),
                                BloomCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${(hours * 365 / 24).round()} days',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.displaySmall,
                                      ),
                                      const Text(
                                        'a year, based on your estimate',
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Getting back just 30 minutes a day gives you about 182 hours a year. A book. A walk. A new beginning.',
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                const Text(
                                  'This is an estimate, not measured phone usage. Your real insights appear after you grant usage access.',
                                ),
                              ],
                            ),
                            3 => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PageHeading(
                                  'Meet your little bloom',
                                  'A companion for the moments you choose yourself.',
                                ),
                                Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Companion(
                                      size: 240,
                                      reducedMotion: c.profile.reduceMotion,
                                    ),
                                  ),
                                ),
                                TextField(
                                  controller: name,
                                  maxLength: 24,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.done,
                                  onChanged: (_) => setState(() {}),
                                  onSubmitted: (_) => _next(),
                                  decoration: InputDecoration(
                                    labelText: 'Companion name',
                                    errorText: name.text.trim().isEmpty
                                        ? 'Give your companion a name'
                                        : null,
                                  ),
                                ),
                                const Text(
                                  'Focus helps it grow. A tired day is just a reminder to rest.',
                                ),
                              ],
                            ),
                            4 => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PageHeading(
                                  'Your phone. Your choice.',
                                  'Choose the permissions that make this useful for you.',
                                ),
                                PermissionsCard(controller: c),
                              ],
                            ),
                            _ => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PageHeading(
                                  'Make room to bloom',
                                  'Which apps pull you away from the things you love?',
                                ),
                                Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Companion(
                                      size: 220,
                                      reducedMotion: c.profile.reduceMotion,
                                    ),
                                  ),
                                ),
                                ListenableBuilder(
                                  listenable: c,
                                  builder: (context, _) => BloomCard(
                                    child: Column(
                                      children: [
                                        Text(
                                          '${c.selectedCount} ${c.selectedCount == 1 ? 'app' : 'apps'} chosen',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleLarge,
                                        ),
                                        const SizedBox(height: 12),
                                        OutlinedButton.icon(
                                          onPressed:
                                              c.access.supported && !saving
                                              ? () => chooseApps(context, c)
                                              : null,
                                          icon: const Icon(Icons.apps_outlined),
                                          label: const Text('Choose apps'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Start small. You can change your apps or permissions anytime in settings.',
                                ),
                              ],
                            ),
                          },
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: saving ? null : _next,
                        child: Text(
                          saving
                              ? 'Saving…'
                              : step == 5
                              ? 'Enter my garden'
                              : step == 0
                              ? 'Let’s make some room'
                              : 'Continue',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
