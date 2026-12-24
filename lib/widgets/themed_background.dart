import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/theme_settings.dart';
import '../theme/palettes.dart';

class ThemedBackground extends StatefulWidget {
  const ThemedBackground({
    super.key,
    required this.settings,
    required this.palette,
    required this.child,
  });

  final ThemeSettings settings;
  final ThemePalette palette;
  final Widget child;

  @override
  State<ThemedBackground> createState() => _ThemedBackgroundState();
}

class _ThemedBackgroundState extends State<ThemedBackground>
    with TickerProviderStateMixin {
  late final AnimationController _auroraCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat(reverse: true);

  late final AnimationController _fxCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..repeat();

  @override
  void dispose() {
    _auroraCtrl.dispose();
    _fxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = widget.palette;
    final style = widget.settings.bgStyle;
    final animOff =
        widget.settings.animation == AnimMode.off || widget.settings.ramEconomy;
    final animateAurora = !animOff && style == BgStyle.aurora;

    final activeEffect = widget.settings.effect != ThemeEffect.none
        ? widget.settings.effect
        : (widget.settings.themeId.startsWith('newyear') &&
                widget.settings.newYearSnow
            ? ThemeEffect.snow
            : ThemeEffect.none);
    final showGarland = widget.settings.newYearGarland;

    return AnimatedContainer(
      duration: widget.settings.animDuration(260),
      decoration: BoxDecoration(
        color: style == BgStyle.solid ? pal.bg : null,
        gradient: style == BgStyle.solid
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [pal.bg, pal.bgEnd],
              ),
      ),
      child: Stack(
        children: [
          if (widget.settings.bgImagePath.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: Builder(
                  builder: (_) {
                    final f = File(widget.settings.bgImagePath);
                    if (!f.existsSync()) return const SizedBox.shrink();
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(
                          f,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                        ColoredBox(
                          color: Colors.black.withValues(
                            alpha: widget.settings.bgImageDim.clamp(0.0, 0.85),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          if (style == BgStyle.aurora && widget.settings.bgImagePath.isEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _auroraCtrl,
                  builder: (context, _) {
                    final t = animateAurora ? _auroraCtrl.value : 0.35;
                    return CustomPaint(
                      painter: _AuroraPainter(
                        colorA:
                            pal.lessonA.withValues(alpha: pal.dark ? 0.16 : 0.10),
                        colorB:
                            pal.breakA.withValues(alpha: pal.dark ? 0.14 : 0.09),
                        shift: t,
                      ),
                    );
                  },
                ),
              ),
            ),
          if (activeEffect != ThemeEffect.none)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _fxCtrl,
                  builder: (context, _) {
                    final t = widget.settings.animation == AnimMode.off
                        ? 0.25
                        : _fxCtrl.value;
                    return CustomPaint(
                      painter: _SeasonalFxPainter(
                        effect: activeEffect,
                        progress: t,
                        accent: pal.accent,
                      ),
                    );
                  },
                ),
              ),
            ),
          widget.child,
          if (showGarland)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 28,
              child: IgnorePointer(
                child: SafeArea(
                  bottom: false,
                  child: AnimatedBuilder(
                    animation: _auroraCtrl,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _GarlandPainter(phase: _auroraCtrl.value),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({
    required this.colorA,
    required this.colorB,
    required this.shift,
  });

  final Color colorA;
  final Color colorB;
  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    final c1 = Offset(
      size.width * (0.2 + 0.25 * shift),
      size.height * (0.15 + 0.08 * shift),
    );
    final r1 = size.shortestSide * 0.72;
    canvas.drawCircle(
      c1,
      r1,
      Paint()
        ..shader = RadialGradient(
          colors: [colorA, colorA.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c1, radius: r1)),
    );

    final c2 = Offset(
      size.width * (0.85 - 0.2 * shift),
      size.height * (0.78 - 0.12 * shift),
    );
    final r2 = size.shortestSide * 0.68;
    canvas.drawCircle(
      c2,
      r2,
      Paint()
        ..shader = RadialGradient(
          colors: [colorB, colorB.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c2, radius: r2)),
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) =>
      oldDelegate.shift != shift ||
      oldDelegate.colorA != colorA ||
      oldDelegate.colorB != colorB;
}

class _SeasonalFxPainter extends CustomPainter {
  _SeasonalFxPainter({
    required this.effect,
    required this.progress,
    required this.accent,
  });

  final ThemeEffect effect;
  final double progress;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    switch (effect) {
      case ThemeEffect.snow:
        final paint = Paint()..color = Colors.white.withValues(alpha: 0.30);
        const count = 28;
        for (var i = 0; i < count; i++) {
          final seed = (i * 73 + 17) % 100;
          final speed = 1 + (i % 3);
          final xBase = (seed / 100.0) * size.width;
          final sway = math.sin((progress * 2 * math.pi) + i) * 10;
          final y = ((progress * speed + (i / count)) % 1.0) * size.height;
          final radius = 1.4 + (i % 3) * 0.8;
          canvas.drawCircle(Offset(xBase + sway, y), radius, paint);
        }
      case ThemeEffect.sakura:
        final paint = Paint()..color = const Color(0xFFFDA4AF).withValues(alpha: 0.42);
        const count = 18;
        for (var i = 0; i < count; i++) {
          final seed = (i * 61 + 11) % 100;
          final x = ((seed / 100.0) * size.width +
                  math.sin((progress * 2 * math.pi) + i) * 18) %
              size.width;
          final y = ((progress * (1 + i % 2) + (i / count)) % 1.0) * size.height;
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(progress * 2 * math.pi + i);
          canvas.drawOval(const Rect.fromLTWH(-4, -2.5, 8, 5), paint);
          canvas.restore();
        }
      case ThemeEffect.leaves:
        final colors = [
          const Color(0xFFF59E0B),
          const Color(0xFFEA580C),
          const Color(0xFFD97706),
        ];
        const count = 16;
        for (var i = 0; i < count; i++) {
          final paint = Paint()
            ..color = colors[i % colors.length].withValues(alpha: 0.40);
          final seed = (i * 83 + 23) % 100;
          final x = ((seed / 100.0) * size.width +
                  math.sin((progress * 2 * math.pi) + i * 1.2) * 20) %
              size.width;
          final y = ((progress * (1 + i % 2) + (i / count)) % 1.0) * size.height;
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(progress * 2 * math.pi + i);
          canvas.drawOval(const Rect.fromLTWH(-5, -2.8, 10, 5.6), paint);
          canvas.restore();
        }
      case ThemeEffect.stars:
        const count = 32;
        for (var i = 0; i < count; i++) {
          final sx = ((i * 37 + 13) % 100) / 100.0 * size.width;
          final sy = ((i * 59 + 7) % 100) / 100.0 * size.height;
          final twinkle =
              0.18 + 0.45 * (0.5 + 0.5 * math.sin(progress * 2 * math.pi + i));
          final r = 1.0 + (i % 3) * 0.6;
          canvas.drawCircle(
            Offset(sx, sy),
            r,
            Paint()..color = Colors.white.withValues(alpha: twinkle),
          );
        }
      case ThemeEffect.rain:
        final paint = Paint()
          ..color = accent.withValues(alpha: 0.24)
          ..strokeWidth = 1.1;
        const count = 30;
        for (var i = 0; i < count; i++) {
          final xBase = ((i * 43 + 5) % 100) / 100.0 * size.width;
          final y = ((progress * 2.5 + (i / count)) % 1.0) * size.height;
          canvas.drawLine(Offset(xBase, y), Offset(xBase - 5, y + 16), paint);
        }
      case ThemeEffect.none:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _SeasonalFxPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.effect != effect;
}

class _GarlandPainter extends CustomPainter {
  _GarlandPainter({required this.phase});

  final double phase;

  static const _colors = [
    Color(0xFFEF4444),
    Color(0xFFFBBF24),
    Color(0xFF10B981),
    Color(0xFF38BDF8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final wirePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path()..moveTo(0, 2);
    const bulbs = 12;
    final step = size.width / bulbs;
    for (var i = 0; i < bulbs; i++) {
      final x1 = i * step + step * 0.5;
      final x2 = (i + 1) * step;
      path.quadraticBezierTo(x1, 10, x2, 2);
    }
    canvas.drawPath(path, wirePaint);

    for (var i = 0; i < bulbs; i++) {
      final x = i * step + step * 0.5;
      final c = _colors[i % _colors.length];
      final pulse = 0.45 + 0.35 * math.sin((phase * 2 * math.pi) + i * 0.9);
      canvas.drawCircle(
        Offset(x, 7),
        5.5,
        Paint()..color = c.withValues(alpha: pulse * 0.35),
      );
      canvas.drawCircle(
        Offset(x, 7),
        2.5,
        Paint()..color = c.withValues(alpha: pulse),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GarlandPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
