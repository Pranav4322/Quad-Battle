import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../controller/game_config.dart';
import '../controller/game_session.dart';
import '../engine/game_state.dart';
import 'board_geometry.dart';

/// Colors for players 0..3.
Color playerColor(int player) {
  const colors = [
    AppColors.player1,
    AppColors.player2,
    AppColors.lavender,
    AppColors.gold,
  ];
  return colors[player % colors.length];
}

/// Draws the board: faint guides, boxes, lines, a touch preview and dots.
class BoardPainter extends CustomPainter {
  BoardPainter({
    required this.session,
    required this.lineProgress,
    required this.captureProgress,
    required this.preview,
  }) : super(
          repaint: Listenable.merge([lineProgress, captureProgress, preview]),
        );

  final GameSession session;

  /// 0..1 while the newest line is drawing in.
  final Animation<double> lineProgress;

  /// 0..1 while newly captured boxes scale in.
  final Animation<double> captureProgress;

  /// The undrawn line under the player's finger, if any.
  final ValueListenable<Line?> preview;

  @override
  void paint(Canvas canvas, Size size) {
    final game = session.game;
    final geometry = BoardGeometry(size: size, rows: game.rows, cols: game.cols);
    final cell = geometry.cell;
    final dotRadius = (cell * 0.075).clamp(3.0, 7.0).toDouble();
    final lineWidth = (cell * 0.09).clamp(3.0, 9.0).toDouble();

    _paintGuides(canvas, geometry, game);
    _paintBoxes(canvas, geometry, cell);
    _paintLines(canvas, geometry, lineWidth);
    _paintPreview(canvas, geometry, lineWidth);
    _paintDots(canvas, geometry, game, dotRadius);
  }

  void _paintGuides(Canvas canvas, BoardGeometry g, GameState game) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.08);
    for (var r = 0; r <= game.rows; r++) {
      for (var c = 0; c < game.cols; c++) {
        final line = Line.horizontal(r, c);
        canvas.drawLine(g.start(line), g.end(line), paint);
      }
    }
    for (var r = 0; r < game.rows; r++) {
      for (var c = 0; c <= game.cols; c++) {
        final line = Line.vertical(r, c);
        canvas.drawLine(g.start(line), g.end(line), paint);
      }
    }
  }

  void _paintBoxes(Canvas canvas, BoardGeometry g, double cell) {
    final game = session.game;
    for (var r = 0; r < game.rows; r++) {
      for (var c = 0; c < game.cols; c++) {
        final owner = game.ownerOf(r, c);
        if (owner == null) continue;

        final isNew = session.lastCaptured.contains(BoxPos(r, c));
        final t = isNew ? captureProgress.value.clamp(0.0, 1.0).toDouble() : 1.0;
        final color = playerColor(owner);

        final half = cell * 0.5 * 0.86 * (0.6 + 0.4 * t);
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: g.boxCenter(r, c),
            width: half * 2,
            height: half * 2,
          ),
          Radius.circular(cell * 0.14),
        );
        canvas.drawRRect(
          rect,
          Paint()..color = color.withValues(alpha: 0.26 * t),
        );
        canvas.drawRRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = color.withValues(alpha: 0.55 * t),
        );

        _paintLabel(canvas, g.boxCenter(r, c), cell, owner, color, t);
      }
    }
  }

  /// Placeholder for avatars: player number (local) or first letter (AI).
  void _paintLabel(
    Canvas canvas,
    Offset center,
    double cell,
    int owner,
    Color color,
    double t,
  ) {
    final config = session.config;
    final name = config.nameOf(owner);
    final label = config.mode == GameMode.local
        ? '${owner + 1}'
        : (name.isEmpty ? '?' : name[0].toUpperCase());

    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: cell * 0.42,
          fontWeight: FontWeight.w600,
          color: color.withValues(alpha: 0.95 * t),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  void _paintLines(Canvas canvas, BoardGeometry g, double lineWidth) {
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = lineWidth * 2.2;
    final core = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = lineWidth;

    session.lineOwners.forEach((line, owner) {
      final a = g.start(line);
      var b = g.end(line);
      if (line == session.lastLine) {
        final t = lineProgress.value.clamp(0.0, 1.0).toDouble();
        b = Offset.lerp(a, b, t)!;
      }
      final color = playerColor(owner);
      glow.color = color.withValues(alpha: 0.18);
      canvas.drawLine(a, b, glow);
      core.color = color;
      canvas.drawLine(a, b, core);
    });
  }

  void _paintPreview(Canvas canvas, BoardGeometry g, double lineWidth) {
    final line = preview.value;
    if (line == null || !session.game.isValidMove(line)) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = lineWidth
      ..color = playerColor(session.game.currentPlayer).withValues(alpha: 0.55);
    canvas.drawLine(g.start(line), g.end(line), paint);
  }

  void _paintDots(
    Canvas canvas,
    BoardGeometry g,
    GameState game,
    double radius,
  ) {
    final paint = Paint()..color = AppColors.textPrimary.withValues(alpha: 0.92);
    for (var r = 0; r <= game.rows; r++) {
      for (var c = 0; c <= game.cols; c++) {
        canvas.drawCircle(g.dot(r, c), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(BoardPainter oldDelegate) =>
      oldDelegate.session != session;
}