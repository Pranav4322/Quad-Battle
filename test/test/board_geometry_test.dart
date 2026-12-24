import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quad_battle/features/game/engine/game_state.dart';
import 'package:quad_battle/features/game/widgets/board_geometry.dart';

void main() {
  const size = Size(400, 400);
  final game = GameState.initial(rows: 4, cols: 4);
  const geometry = BoardGeometry(size: size, rows: 4, cols: 4);

  test('board fits inside the area and is centered', () {
    final first = geometry.dot(0, 0);
    final last = geometry.dot(4, 4);
    expect(first.dx, greaterThanOrEqualTo(BoardGeometry.padding));
    expect(last.dx, lessThanOrEqualTo(size.width - BoardGeometry.padding));
    expect(first.dx + last.dx, closeTo(size.width, 0.001));
    expect(first.dy + last.dy, closeTo(size.height, 0.001));
  });

  test('non-square areas still keep boxes square', () {
    const wide = BoardGeometry(size: Size(800, 400), rows: 4, cols: 4);
    expect(wide.cell, closeTo((400 - 2 * BoardGeometry.padding) / 4, 0.001));
  });

  test('touching the middle of a line selects it', () {
    for (final line in [
      const Line.horizontal(0, 0),
      const Line.horizontal(4, 3),
      const Line.vertical(0, 0),
      const Line.vertical(3, 4),
      const Line.horizontal(2, 1),
    ]) {
      final hit = geometry.hitTest(geometry.midpoint(line) + const Offset(2, 3), game);
      expect(hit, line);
    }
  });

  test('touching the middle of a box selects nothing', () {
    expect(geometry.hitTest(geometry.boxCenter(1, 1), game), isNull);
  });

  test('touching far outside the board selects nothing', () {
    expect(geometry.hitTest(const Offset(399, 399), game), isNull);
  });

  test('already drawn lines cannot be selected', () {
    final drawn = game.play(const Line.horizontal(0, 0)).state;
    expect(
      geometry.hitTest(geometry.midpoint(const Line.horizontal(0, 0)), drawn),
      isNot(const Line.horizontal(0, 0)),
    );
  });

  test('line endpoints are adjacent dots', () {
    const h = Line.horizontal(1, 2);
    expect(geometry.start(h), geometry.dot(1, 2));
    expect(geometry.end(h), geometry.dot(1, 3));
    const v = Line.vertical(1, 2);
    expect(geometry.start(v), geometry.dot(1, 2));
    expect(geometry.end(v), geometry.dot(2, 2));
  });
}