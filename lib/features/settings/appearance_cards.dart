import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/theme/app_theme.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/core/widgets/companion.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

/// Lets the user restyle their companion: color, shape and accessory.
class CompanionLookCard extends StatelessWidget {
  const CompanionLookCard({super.key, required this.controller});
  final WellbeingController controller;

  void _save(BuildContext context, CompanionLook look) => runAction(
    context,
    () => controller.update(controller.profile.copyWith(look: look)),
  );

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final look = c.profile.look;
    final scheme = Theme.of(context).colorScheme;
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
    Widget chips(
      List<String> names,
      int selected,
      CompanionLook Function(int) pick,
    ) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < names.length; i++)
          ChoiceChip(
            label: Text(names[i]),
            selected: selected == i,
            onSelected: c.saving ? null : (_) => _save(context, pick(i)),
          ),
      ],
    );
    return BloomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your companion',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text('Tap your companion to say hello.'),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Companion(
                size: 160,
                health: c.health,
                stage: c.stage,
                look: look,
                reducedMotion: c.profile.reduceMotion,
              ),
            ),
          ),
          label('Color'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var i = 0; i < CompanionStyles.palettes.length; i++)
                _Swatch(
                  palette: CompanionStyles.palettes[i],
                  selected: look.color == i,
                  reduceMotion: c.profile.reduceMotion,
                  ring: scheme.onSurface,
                  onTap: c.saving
                      ? null
                      : () => _save(context, look.copyWith(color: i)),
                ),
            ],
          ),
          label('Shape'),
          chips(
            CompanionStyles.shapes,
            look.shape,
            (i) => look.copyWith(shape: i),
          ),
          label('Accessory'),
          chips(
            CompanionStyles.accessories,
            look.accessory,
            (i) => look.copyWith(accessory: i),
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.palette,
    required this.selected,
    required this.reduceMotion,
    required this.ring,
    required this.onTap,
  });
  final CompanionPalette palette;
  final bool selected, reduceMotion;
  final Color ring;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '${palette.name} companion',
    child: Tooltip(
      message: palette.name,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: AnimatedContainer(
          duration: motionFor(context, reduceMotion, 120),
          curve: Curves.easeOut,
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? ring : Colors.transparent,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [palette.hi, palette.base, palette.lo],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Launcher name and icon presets. Android only allows switching between
/// names and icons built into the app, so the user picks from these.
class AppIconCard extends StatelessWidget {
  const AppIconCard({super.key, required this.controller});
  final WellbeingController controller;
  static const presets = [
    (id: 'unscroll', name: 'Unscroll', note: 'Default', bg: Color(0xFF050505)),
    (
      id: 'stillpoint',
      name: 'Stillpoint',
      note: 'Quiet ring',
      bg: Color(0xFF0E0E0E),
    ),
    (
      id: 'brainbloom',
      name: 'BrainBloom',
      note: 'Classic',
      bg: Color(0xFF17142F),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = controller;
    if (c.access.platform != 'android') return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: BloomCard(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'App name and icon',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Changes how the app appears on your home screen.'),
            ),
            for (final p in presets)
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: p.bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: scheme.outline),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    p.name[0],
                    style: const TextStyle(
                      color: BloomColors.bright,
                      fontSize: 18,
                    ),
                  ),
                ),
                title: Text(p.name),
                subtitle: Text(p.note),
                selected: c.profile.appIcon == p.id,
                selectedColor: scheme.onSurface,
                trailing: c.profile.appIcon == p.id
                    ? Icon(Icons.check_circle, color: scheme.tertiary)
                    : null,
                onTap: c.saving || c.profile.appIcon == p.id
                    ? null
                    : () => runAction(context, () async {
                        await c.setAppIcon(p.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Now called ${p.name}. Your launcher may take a moment to update.',
                              ),
                            ),
                          );
                        }
                      }),
              ),
          ],
        ),
      ),
    );
  }
}
