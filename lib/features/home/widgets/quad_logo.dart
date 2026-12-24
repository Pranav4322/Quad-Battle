import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Quad Battle logo: a small box-and-dots mark next to the wordmark.
class QuadLogo extends StatelessWidget {
  const QuadLogo({super.key, this.scale = 1});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Quad Battle',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              size: Size.square(64 * scale),
              painter: const _LogoMarkPainter(),
            ),
            SizedBox(width: 14 * scale),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'QUAD',
                  style: TextStyle(
                    fontSize: 22 * scale,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 4,
                    height: 1,
                  ),
                ),
                ShaderMask(
                  shaderCallback: (rect) => AppColors.brand.createShader(rect),
                  child: Text(
                    'BATTLE',
                    style: TextStyle(
                      fontSize: 46 * scale,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      height: 1.05,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.width * 0.12;
    final box = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    final stroke = size.width * 0.06;

    Paint side(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;

    final cyan = side(AppColors.cyan);
    final pink = side(AppColors.pink);

    // Two sides in each player's color.
    canvas.drawLine(box.topLeft, box.bottomLeft, cyan);
    canvas.drawLine(box.bottomLeft, box.bottomRight, cyan);
    canvas.drawLine(box.topLeft, box.topRight, pink);
    canvas.drawLine(box.topRight, box.bottomRight, pink);

    // Corner dots and smaller midpoint dots.
    final corner = Paint()..color = Colors.white;
    final mid = Paint()..color = Colors.white.withValues(alpha: 0.8);
    for (final p in [
      box.topLeft,
      box.topRight,
      box.bottomLeft,
      box.bottomRight,
    ]) {
      canvas.drawCircle(p, size.width * 0.075, corner);
    }
    for (final p in [
      box.topCenter,
      box.bottomCenter,
      box.centerLeft,
      box.centerRight,
    ]) {
      canvas.drawCircle(p, size.width * 0.045, mid);
    }
  }

  @override
  bool shouldRepaint(_LogoMarkPainter oldDelegate) => false;
}