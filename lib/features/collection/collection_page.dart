import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/core/widgets/companion.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class CollectionPage extends StatelessWidget {
  const CollectionPage({super.key, required this.controller});
  final WellbeingController controller;
  static const stages = [
    ('A little seed', 0),
    ('First sprout', 30),
    ('In full bloom', 120),
    ('Growing wild', 300),
    ('A thriving garden', 600),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your collection')),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ContentPage(
          children: [
            const PageHeading(
              'Good things grow slowly.',
              'Every completed focus session helps your companion grow.',
            ),
            for (int i = 0; i < stages.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: BloomCard(
                  child: LayoutBuilder(
                    builder: (context, constraints) => Row(
                      children: [
                        Opacity(
                          opacity: controller.stage >= i ? 1 : .3,
                          child: Companion(
                            size: constraints.maxWidth < 260 ? 72 : 100,
                            stage: i,
                            reducedMotion: true,
                            look: controller.profile.look,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stages[i].$1,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                controller.stage >= i
                                    ? 'Unlocked · a little win'
                                    : 'Unlock at ${stages[i].$2} focused minutes',
                              ),
                            ],
                          ),
                        ),
                        ExcludeSemantics(
                          child: Icon(
                            controller.stage >= i
                                ? Icons.check_circle_outline
                                : Icons.lock_outline,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const Text(
              'Growth is based on completed focus time recorded over the last year. Nothing to buy. Just room to grow.',
            ),
          ],
        ),
      ),
    ),
  );
}
