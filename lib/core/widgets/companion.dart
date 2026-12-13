import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stop_doom_scrolling/core/theme/app_theme.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/growth.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/profile.dart';

/// A body material: highlight, base and shade.
typedef CompanionPalette = ({String name, Color hi, Color base, Color lo});

abstract final class CompanionStyles {
  static const List<CompanionPalette> palettes = [
    (
      name: 'Graphite',
      hi: Color(0xFF4A4B4E),
      base: Color(0xFF2C2D2F),
      lo: Color(0xFF161718),
    ),
    (
      name: 'Silver',
      hi: Color(0xFFF0F1F2),
      base: Color(0xFFC4C6C9),
      lo: Color(0xFF8F9195),
    ),
    (
      name: 'Mint',
      hi: Color(0xFFB4F5EC),
      base: Color(0xFF3FD6C6),
      lo: Color(0xFF1C8F84),
    ),
    (
      name: 'Sand',
      hi: Color(0xFFF4E9D3),
      base: Color(0xFFD6C09A),
      lo: Color(0xFF9E855C),
    ),
    (
      name: 'Rose',
      hi: Color(0xFFFAD6DB),
      base: Color(0xFFE59AA6),
      lo: Color(0xFFAE6070),
    ),
    (
      name: 'Sky',
      hi: Color(0xFFD7E6FB),
      base: Color(0xFF8DB5EE),
      lo: Color(0xFF537BB8),
    ),
  ];
  static const shapes = ['Pebble', 'Round', 'Bean', 'Block'];
  static const accessories = ['Sprout', 'Antenna', 'Halo', 'None'];
  static CompanionPalette palette(int i) =>
      palettes[i.clamp(0, palettes.length - 1)];
}

/// Code-drawn companion: no network assets or heavyweight animation runtime.
/// It breathes, blinks and hops when tapped; all motion stops for reduced motion.
class Companion extends StatefulWidget {
  const Companion({
    super.key,
    this.size = 240,
    this.health = 100,
    this.stage = 0,
    this.reducedMotion = false,
    this.sleeping = false,
    this.look = const CompanionLook(),
  });
  final double size;
  final int health, stage;
  final bool reducedMotion, sleeping;
  final CompanionLook look;
  @override
  State<Companion> createState() => _CompanionState();
}

class _CompanionState extends State<Companion>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  late final blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4600),
  );
  late final hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Listenable frame = Listenable.merge([breath, blink, hop]);
  bool get _still =>
      widget.reducedMotion || MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _motion();
    } else {
      breath.stop();
      blink.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion();
  }

  @override
  void didUpdateWidget(Companion oldWidget) {
    super.didUpdateWidget(oldWidget);
    _motion();
  }

  void _motion() {
    if (_still) {
      breath.stop();
      blink.stop();
      hop.reset();
    } else {
      if (!breath.isAnimating) breath.repeat(reverse: true);
      if (!blink.isAnimating) blink.repeat();
    }
  }

  void _tap() {
    if (_still || hop.isAnimating) return;
    HapticFeedback.lightImpact();
    hop.forward(from: 0);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    breath.dispose();
    blink.dispose();
    hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'Your companion is ${Growth.mood(widget.health).toLowerCase()}, health ${widget.health} out of 100',
    image: true,
    child: ExcludeSemantics(
      child: GestureDetector(
        onTap: _tap,
        child: RepaintBoundary(
          child: SizedBox.square(
            dimension: widget.size,
            // Health changes glide instead of jumping.
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: widget.health.toDouble()),
              duration: _still
                  ? Duration.zero
                  : const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              builder: (context, health, _) => AnimatedBuilder(
                animation: frame,
                builder: (context, _) => CustomPaint(
                  painter: _CompanionPainter(
                    breath: Curves.easeInOut.transform(breath.value),
                    blink: _blinkAmount(blink.value),
                    hop: hop.value,
                    health: health,
                    stage: widget.stage,
                    sleeping: widget.sleeping,
                    look: widget.look,
                    light: Theme.of(context).brightness == Brightness.light,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  /// Eyes close briefly near the end of each blink cycle.
  static double _blinkAmount(double t) =>
      t < .94 ? 0 : math.sin((t - .94) / .06 * math.pi);
}

class _CompanionPainter extends CustomPainter {
  _CompanionPainter({
    required this.breath,
    required this.blink,
    required this.hop,
    required this.health,
    required this.stage,
    required this.sleeping,
    required this.look,
    required this.light,
  });
  final double breath, blink, hop, health;
  final int stage;
  final bool sleeping, light;
  final CompanionLook look;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 260, size.height / 260);
    final paint = Paint()..isAntiAlias = true;
    final pal = CompanionStyles.palette(look.color);
    final ink = pal.base.computeLuminance() > .3
        ? BloomColors.inverseInk
        : BloomColors.bright;

    // Static pool of white light behind the object.
    paint.shader =
        RadialGradient(
          colors: [
            (light ? Colors.black : Colors.white).withValues(alpha: .09),
            (light ? Colors.black : Colors.white).withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(center: const Offset(130, 118), radius: 125),
        );
    canvas.drawCircle(const Offset(130, 118), 125, paint);
    paint.shader = null;

    // Hop: rise on a sine arc, squash on take-off and landing.
    final lift = math.sin(hop * math.pi) * 22;
    final squash = math.sin(hop * math.pi * 2) * .07;
    paint.color = Colors.black.withValues(alpha: light ? .08 : .5);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(130, 228),
        width: 120 - lift,
        height: 14,
      ),
      paint,
    );

    final y = 130 - breath * 5 - lift;
    final w = (136 + breath * 3) * (1 + squash);
    final h = (140 + breath * 3) * (1 - squash);
    final (bw, bh, radius) = switch (look.shape) {
      1 => (w, w, w / 2),
      2 => (w * .86, h * 1.08, w * .43),
      3 => (w, h * .96, 30.0),
      _ => (w, h, 64.0),
    };
    final body = Rect.fromCenter(
      center: Offset(130, y + 16 + (h - bh) / 2),
      width: bw,
      height: bh,
    );
    final top = body.top;
    paint.shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [pal.hi, pal.base, pal.lo],
    ).createShader(body);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(radius)),
      paint,
    );
    paint.shader = null;
    // Hairline edge separates dark bodies from the dark ground.
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: .08);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(radius)),
      paint,
    );
    paint.style = PaintingStyle.fill;

    // Little feet.
    paint.color = pal.lo;
    final footY = body.bottom - 2;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(104, footY), width: 28, height: 14),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(156, footY), width: 28, height: 14),
      paint,
    );

    _accessory(canvas, paint, top, pal);

    // Face.
    final eyeY = y + 8;
    paint.color = ink;
    final closed = sleeping || health < 25;
    if (closed) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(108, eyeY), width: 16, height: 10),
        0,
        math.pi,
        false,
        paint,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(152, eyeY), width: 16, height: 10),
        0,
        math.pi,
        false,
        paint,
      );
      paint.style = PaintingStyle.fill;
    } else {
      final eyeH = math.max(1.5, 14 * (1 - blink));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(108, eyeY), width: 9, height: eyeH),
          const Radius.circular(5),
        ),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(152, eyeY), width: 9, height: eyeH),
          const Radius.circular(5),
        ),
        paint,
      );
    }
    // Mouth curve follows health smoothly: frown → flat → smile.
    final smile = ((health - 45) / 55).clamp(-1.0, 1.0) * 7;
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(120, y + 30)
        ..quadraticBezierTo(130, y + 30 + smile, 140, y + 30),
      paint,
    );
    paint.style = PaintingStyle.fill;

    // Growth stage: one quiet light mark per stage reached.
    paint.color = (light ? BloomColors.inverseInk : BloomColors.bright)
        .withValues(alpha: .55);
    const marks = [
      Offset(40, 82),
      Offset(218, 62),
      Offset(226, 160),
      Offset(34, 168),
    ];
    for (var i = 0; i < stage.clamp(0, 4); i++) {
      canvas.drawCircle(marks[i], 2.6, paint);
    }
    canvas.restore();
  }

  void _accessory(
    Canvas canvas,
    Paint paint,
    double top,
    CompanionPalette pal,
  ) {
    switch (look.accessory) {
      case 0: // Sprout, flowering with growth.
        paint
          ..color = pal.lo
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(130, top + 2), Offset(131, top - 26), paint);
        paint.style = PaintingStyle.fill;
        paint.color = pal.hi;
        canvas.drawPath(
          Path()
            ..moveTo(132, top - 22)
            ..quadraticBezierTo(99, top - 60, 88, top - 38)
            ..quadraticBezierTo(92, top - 15, 132, top - 22),
          paint,
        );
        paint.color = pal.base;
        canvas.drawPath(
          Path()
            ..moveTo(130, top - 14)
            ..quadraticBezierTo(139, top - 54, 173, top - 43)
            ..quadraticBezierTo(169, top - 17, 130, top - 14),
          paint,
        );
        if (stage >= 3) {
          for (final flower in [
            Offset(130, top - 34),
            if (stage >= 4) Offset(160, top - 46),
          ]) {
            paint.color = BloomColors.bright;
            for (var i = 0; i < 5; i++) {
              final a = i * math.pi * 2 / 5;
              canvas.drawCircle(
                flower + Offset(math.cos(a) * 5, math.sin(a) * 5),
                4,
                paint,
              );
            }
            paint.color = BloomColors.live;
            canvas.drawCircle(flower, 2.5, paint);
          }
        }
      case 1: // Antenna with the live signal when thriving.
        paint
          ..color = pal.lo
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(130, top + 2), Offset(130, top - 28), paint);
        paint.style = PaintingStyle.fill;
        paint.color = health >= 85 ? BloomColors.live : pal.hi;
        canvas.drawCircle(Offset(130, top - 32), 6, paint);
      case 2: // Halo.
        paint
          ..color = (light ? BloomColors.inverseInk : BloomColors.bright)
              .withValues(alpha: .8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(130, top - 18), width: 64, height: 14),
          paint,
        );
        paint.style = PaintingStyle.fill;
    }
  }

  @override
  bool shouldRepaint(_CompanionPainter old) =>
      breath != old.breath ||
      blink != old.blink ||
      hop != old.hop ||
      health != old.health ||
      stage != old.stage ||
      sleeping != old.sleeping ||
      light != old.light ||
      look.color != old.look.color ||
      look.shape != old.look.shape ||
      look.accessory != old.look.accessory;
}
