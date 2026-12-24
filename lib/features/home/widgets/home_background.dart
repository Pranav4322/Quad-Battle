import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Home screen backdrop. Shows [assetPath] if the image exists, otherwise a
/// painted night-city scene, so the app never breaks on a missing file.
class HomeBackground extends StatelessWidget {
  const HomeBackground({super.key, this.assetPath = defaultAsset});

  static const String defaultAsset = 'assets/images/backgrounds/home_sakura.jpg';

  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const CustomPaint(painter: _NightCityPainter()),
        if (assetPath != null)
          Image.asset(
            assetPath!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        // Darkens the top and bottom so text and buttons stay readable.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.30),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.50),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
      ],
    );
  }
}

class _NightCityPainter extends CustomPainter {
  const _NightCityPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0A0F2C),
            Color(0xFF1A1F5C),
            Color(0xFF5B3A8E),
            Color(0xFFD87BB8),
          ],
          stops: [0, 0.45, 0.78, 1],
        ).createShader(rect),
    );

    final random = math.Random(42); // fixed seed: same scene every time

    // Stars.
    final star = Paint();
    for (var i = 0; i < 70; i++) {
      star.color =
          Colors.white.withValues(alpha: 0.25 + random.nextDouble() * 0.6);
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.55,
        ),
        0.6 + random.nextDouble() * 1.1,
        star,
      );
    }

    // Moon with a soft glow.
    final moon = Offset(size.width * 0.82, size.height * 0.14);
    final moonRadius = size.shortestSide * 0.07;
    canvas.drawCircle(
      moon,
      moonRadius * 2.2,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withValues(alpha: 0.22), Colors.transparent],
        ).createShader(Rect.fromCircle(center: moon, radius: moonRadius * 2.2)),
    );
    canvas.drawCircle(moon, moonRadius, Paint()..color = const Color(0xFFE9E6FF));

    // City skyline with lit windows.
    final building = Paint()..color = const Color(0xFF0B0E2A);
    final window = Paint();
    var x = 0.0;
    while (x < size.width) {
      final w = 18 + random.nextDouble() * 34;
      final h = size.height * (0.08 + random.nextDouble() * 0.14);
      final top = size.height - h;
      canvas.drawRect(Rect.fromLTWH(x, top, w, h), building);
      for (var wy = top + 6; wy < size.height - 6; wy += 9) {
        for (var wx = x + 4; wx < x + w - 4; wx += 8) {
          if (random.nextDouble() < 0.35) {
            window.color = const Color(0xFFFFD27F)
                .withValues(alpha: 0.5 + random.nextDouble() * 0.4);
            canvas.drawRect(Rect.fromLTWH(wx, wy, 3, 4), window);
          }
        }
      }
      x += w + 2;
    }

    // Sakura petals drifting on the left side.
    final petal = Paint();
    for (var i = 0; i < 40; i++) {
      petal.color =
          AppColors.pink.withValues(alpha: 0.15 + random.nextDouble() * 0.35);
      canvas.save();
      canvas.translate(
        random.nextDouble() * size.width * 0.45,
        random.nextDouble() * size.height * 0.5,
      );
      canvas.rotate(random.nextDouble() * math.pi);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: 7 + random.nextDouble() * 6,
          height: 4,
        ),
        petal,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_NightCityPainter oldDelegate) => false;
}