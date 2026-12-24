import 'package:flutter/material.dart';
import '../theme/palettes.dart';

/// Основная иконка-мордочка приложения для левого верхнего угла главной.
/// Форма всегда остаётся неизменной (утверждённая мордочка: залитые ушки,
/// полностью круглые глаза, треугольный носик, улыбка `:3`),
/// но цвета автоматически подстраиваются под выбранную тему.
class MascotBadge extends StatelessWidget {
  const MascotBadge({
    super.key,
    required this.palette,
    this.size = 38,
    this.onTap,
  });

  final ThemePalette palette;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.surfaceSolid,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: palette.accent.withValues(alpha: 0.55),
          width: 1.2,
        ),
      ),
      child: CustomPaint(
        painter: _MascotFacePainter(
          strokeColor: palette.onBg,
          fillColor: palette.onBg,
        ),
      ),
    );

    if (onTap == null) return badge;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size * 0.28),
      child: badge,
    );
  }
}

class _MascotFacePainter extends CustomPainter {
  _MascotFacePainter({
    required this.strokeColor,
    required this.fillColor,
  });

  final Color strokeColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    // Left ear outline
    final leftEar = Path()
      ..moveTo(w * 0.21, h * 0.44)
      ..quadraticBezierTo(w * 0.19, h * 0.19, w * 0.26, h * 0.19)
      ..quadraticBezierTo(w * 0.35, h * 0.22, w * 0.40, h * 0.35);
    canvas.drawPath(leftEar, stroke);

    // Left inner ear filled
    final leftInner = Path()
      ..moveTo(w * 0.26, h * 0.40)
      ..quadraticBezierTo(w * 0.25, h * 0.27, w * 0.28, h * 0.27)
      ..quadraticBezierTo(w * 0.33, h * 0.29, w * 0.35, h * 0.36)
      ..close();
    canvas.drawPath(leftInner, fill);

    // Right ear outline
    final rightEar = Path()
      ..moveTo(w * 0.79, h * 0.44)
      ..quadraticBezierTo(w * 0.81, h * 0.19, w * 0.74, h * 0.19)
      ..quadraticBezierTo(w * 0.65, h * 0.22, w * 0.60, h * 0.35);
    canvas.drawPath(rightEar, stroke);

    // Right inner ear filled
    final rightInner = Path()
      ..moveTo(w * 0.74, h * 0.40)
      ..quadraticBezierTo(w * 0.75, h * 0.27, w * 0.72, h * 0.27)
      ..quadraticBezierTo(w * 0.67, h * 0.29, w * 0.65, h * 0.36)
      ..close();
    canvas.drawPath(rightInner, fill);

    // Completely round solid eyes
    final eyeR = w * 0.068;
    canvas.drawCircle(Offset(w * 0.35, h * 0.56), eyeR, fill);
    canvas.drawCircle(Offset(w * 0.65, h * 0.56), eyeR, fill);

    // Small rounded-triangle nose
    final nose = Path()
      ..moveTo(w * 0.44, h * 0.65)
      ..quadraticBezierTo(w * 0.50, h * 0.63, w * 0.56, h * 0.65)
      ..quadraticBezierTo(w * 0.52, h * 0.71, w * 0.50, h * 0.71)
      ..quadraticBezierTo(w * 0.48, h * 0.71, w * 0.44, h * 0.65)
      ..close();
    canvas.drawPath(nose, fill);

    // Graceful 'w' mouth
    final mouth = Path()
      ..moveTo(w * 0.38, h * 0.75)
      ..quadraticBezierTo(w * 0.43, h * 0.83, w * 0.50, h * 0.73)
      ..quadraticBezierTo(w * 0.57, h * 0.83, w * 0.62, h * 0.75);
    canvas.drawPath(mouth, stroke..strokeWidth = w * 0.052);
  }

  @override
  bool shouldRepaint(covariant _MascotFacePainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.fillColor != fillColor;
}
