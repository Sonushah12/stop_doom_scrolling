import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/theme/app_theme.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/growth.dart';

/// Code-drawn companion: no network assets or heavyweight animation runtime.
class Companion extends StatefulWidget {
  const Companion({
    super.key,
    this.size = 240,
    this.health = 100,
    this.stage = 0,
    this.reducedMotion = false,
    this.sleeping = false,
  });
  final double size;
  final int health, stage;
  final bool reducedMotion, sleeping;
  @override
  State<Companion> createState() => _CompanionState();
}

class _CompanionState extends State<Companion>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController animation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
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
      animation.stop();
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
    if (widget.reducedMotion || MediaQuery.disableAnimationsOf(context)) {
      animation.stop();
    } else if (!animation.isAnimating) {
      animation.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'Your companion is ${Growth.mood(widget.health).toLowerCase()}, health ${widget.health} out of 100',
    image: true,
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, _) => CustomPaint(
              painter: _CompanionPainter(
                breath: animation.value,
                health: widget.health,
                stage: widget.stage,
                sleeping: widget.sleeping,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _CompanionPainter extends CustomPainter {
  _CompanionPainter({
    required this.breath,
    required this.health,
    required this.stage,
    required this.sleeping,
  });
  final double breath;
  final int health, stage;
  final bool sleeping;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 260, size.height / 260);
    final paint = Paint()..isAntiAlias = true;
    paint.color = BloomColors.lavender.withValues(alpha: .07);
    canvas.drawCircle(const Offset(130, 124), 113, paint);
    paint.color = BloomColors.mint.withValues(alpha: .08);
    canvas.drawCircle(const Offset(130, 125), 88, paint);
    paint.color = BloomColors.night.withValues(alpha: .24);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(130, 227), width: 126, height: 18),
      paint,
    );
    final y = 130 - breath * 5;
    final body = Rect.fromCenter(
      center: Offset(130, y + 16),
      width: 137 + breath * 3,
      height: 143 + breath * 3,
    );
    paint.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFB8F4D9), BloomColors.mint, Color(0xFF4FA987)],
    ).createShader(body);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(66)),
      paint,
    );
    paint.shader = null;
    paint.color = const Color(0xFF3E8B6A);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(69, y + 41), width: 19, height: 31),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(190, y + 41), width: 19, height: 31),
      paint,
    );
    paint.color = BloomColors.mint;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(100, y + 90), width: 26, height: 15),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(160, y + 90), width: 26, height: 15),
      paint,
    );
    paint
      ..color = const Color(0xFF24664A)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(130, y - 49), Offset(131, y - 79), paint);
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0xFFA9EEA4);
    final leaf = Path()
      ..moveTo(132, y - 75)
      ..quadraticBezierTo(99, y - 113, 88, y - 91)
      ..quadraticBezierTo(92, y - 68, 132, y - 75);
    canvas.drawPath(leaf, paint);
    paint.color = BloomColors.mint;
    canvas.drawPath(
      Path()
        ..moveTo(130, y - 67)
        ..quadraticBezierTo(139, y - 107, 173, y - 96)
        ..quadraticBezierTo(169, y - 70, 130, y - 67),
      paint,
    );
    if (stage >= 2) {
      paint.color = BloomColors.lavender;
      canvas.drawCircle(Offset(130, y - 89), 10, paint);
      paint.color = BloomColors.cream;
      canvas.drawCircle(Offset(130, y - 89), 4, paint);
    }
    if (stage >= 3) {
      for (final flower in [
        Offset(89, y - 73),
        Offset(171, y - 78),
        if (stage >= 4) Offset(151, y - 103),
      ]) {
        paint.color = BloomColors.lavender;
        for (var i = 0; i < 5; i++) {
          canvas.drawCircle(
            flower +
                Offset(
                  math.cos(i * math.pi * 2 / 5) * 6,
                  math.sin(i * math.pi * 2 / 5) * 6,
                ),
            5,
            paint,
          );
        }
        paint.color = BloomColors.cream;
        canvas.drawCircle(flower, 3, paint);
      }
    }
    paint.color = BloomColors.night;
    if (sleeping || health < 25) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(106, y + 10), width: 18, height: 12),
        0,
        math.pi,
        false,
        paint,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(155, y + 10), width: 18, height: 12),
        0,
        math.pi,
        false,
        paint,
      );
    } else {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(106, y + 10), width: 9, height: 13),
        paint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(155, y + 10), width: 9, height: 13),
        paint,
      );
    }
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(130, y + 29), width: 21, height: 14),
      health >= 45 ? 0 : math.pi,
      math.pi,
      false,
      paint,
    );
    paint
      ..style = PaintingStyle.fill
      ..color = BloomColors.coral.withValues(alpha: .55);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(91, y + 24), width: 19, height: 9),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(169, y + 24), width: 19, height: 9),
      paint,
    );
    for (final point in [
      const Offset(38, 78),
      const Offset(214, 59),
      const Offset(224, 161),
    ]) {
      paint.color = BloomColors.lavender.withValues(alpha: .7);
      canvas.drawCircle(point, 3, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CompanionPainter old) =>
      breath != old.breath ||
      health != old.health ||
      stage != old.stage ||
      sleeping != old.sleeping;
}
