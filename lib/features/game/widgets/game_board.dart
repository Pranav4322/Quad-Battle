import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controller/game_session.dart';
import '../engine/game_state.dart';
import 'board_geometry.dart';
import 'board_painter.dart';

/// The interactive board. Touch (or drag) to preview a line, lift to draw it.
class GameBoard extends StatefulWidget {
  const GameBoard({super.key, required this.session, required this.onLine});

  final GameSession session;
  final ValueChanged<Line> onLine;

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: 1,
  );

  late final Animation<double> _lineProgress = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.5, curve: Curves.easeOut),
  );

  late final Animation<double> _captureProgress = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
  );

  final ValueNotifier<Line?> _preview = ValueNotifier<Line?>(null);

  @override
  void didUpdateWidget(GameBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final s = widget.session;
    final o = oldWidget.session;
    if (s.lastLine == null) {
      _controller.value = 1; // after undo or restart: nothing to animate
    } else if (s.lastLine != o.lastLine ||
        s.history.length != o.history.length) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _preview.dispose();
    super.dispose();
  }

  void _updatePreview(Offset point, Size size) {
    final s = widget.session;
    if (!s.isHumanTurn) {
      _preview.value = null;
      return;
    }
    final geometry = BoardGeometry(
      size: size,
      rows: s.game.rows,
      cols: s.game.cols,
    );
    _preview.value = geometry.hitTest(point, s.game);
  }

  void _commit() {
    final line = _preview.value;
    _preview.value = null;
    if (line != null) widget.onLine(line);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        final size = Size.square(side);

        return Center(
          child: SizedBox(
            key: const Key('game_board_surface'),
            width: side,
            height: side,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => _updatePreview(e.localPosition, size),
              onPointerMove: (e) => _updatePreview(e.localPosition, size),
              onPointerUp: (_) => _commit(),
              onPointerCancel: (_) => _preview.value = null,
              child: RepaintBoundary(
                child: CustomPaint(
                  size: size,
                  painter: BoardPainter(
                    session: widget.session,
                    lineProgress: _lineProgress,
                    captureProgress: _captureProgress,
                    preview: _preview,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}