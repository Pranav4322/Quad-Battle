import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quad_battle/core/theme/app_theme.dart';
import 'package:quad_battle/features/game/controller/game_config.dart';
import 'package:quad_battle/features/game/controller/game_controller.dart';
import 'package:quad_battle/features/game/engine/game_state.dart';
import 'package:quad_battle/features/game/game_screen.dart';
import 'package:quad_battle/features/game/widgets/board_geometry.dart';

Future<void> pumpGame(WidgetTester tester, {int size = 4}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        gameConfigProvider.overrideWith((ref) => GameConfig(boardSize: size)),
      ],
      child: MaterialApp(theme: AppTheme.dark, home: const GameScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapLine(WidgetTester tester, Line line, int size) async {
  final surface = find.byKey(const Key('game_board_surface'));
  final topLeft = tester.getTopLeft(surface);
  final geometry = BoardGeometry(
    size: tester.getSize(surface),
    rows: size,
    cols: size,
  );
  await tester.tapAt(topLeft + geometry.midpoint(line));
  await tester.pump();
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(GameScreen)));

void main() {
  testWidgets('shows both players, scores and the first turn', (tester) async {
    await pumpGame(tester);

    expect(find.text('Player 1'), findsOneWidget);
    expect(find.text('Player 2'), findsOneWidget);
    expect(find.text('0 Boxes'), findsNWidgets(2));
    expect(find.text("Player 1's turn"), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
  });

  testWidgets('tapping the board draws a line and passes the turn',
      (tester) async {
    await pumpGame(tester);
    await tapLine(tester, const Line.horizontal(0, 0), 4);
    await tester.pumpAndSettle();

    final session = containerOf(tester).read(gameControllerProvider);
    expect(session.history.length, 1);
    expect(session.lineOwners[const Line.horizontal(0, 0)], 0);
    expect(find.text("Player 2's turn"), findsOneWidget);
  });

  testWidgets('completing a box scores it and keeps the turn', (tester) async {
    await pumpGame(tester);
    await tapLine(tester, const Line.horizontal(0, 0), 4); // P1
    await tapLine(tester, const Line.vertical(0, 0), 4); // P2
    await tapLine(tester, const Line.vertical(0, 1), 4); // P1
    await tapLine(tester, const Line.horizontal(1, 0), 4); // P2 captures
    await tester.pumpAndSettle();

    expect(find.text('1 Boxes'), findsOneWidget);
    expect(find.text("Player 2's turn"), findsOneWidget);
  });

  testWidgets('Undo reverts the last move', (tester) async {
    await pumpGame(tester);
    await tapLine(tester, const Line.horizontal(0, 0), 4);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('undo_button')));
    await tester.pumpAndSettle();

    final session = containerOf(tester).read(gameControllerProvider);
    expect(session.history, isEmpty);
    expect(find.text("Player 1's turn"), findsOneWidget);
  });

  testWidgets('Pause opens a menu that Resume closes', (tester) async {
    await pumpGame(tester);
    await tester.tap(find.byKey(const Key('pause_button')));
    await tester.pumpAndSettle();

    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Quit to Home'), findsOneWidget);

    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsNothing);
  });

  testWidgets('Restart from the pause menu clears the board', (tester) async {
    await pumpGame(tester);
    await tapLine(tester, const Line.horizontal(0, 0), 4);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('pause_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart'));
    await tester.pumpAndSettle();

    final session = containerOf(tester).read(gameControllerProvider);
    expect(session.history, isEmpty);
    expect(session.lineOwners, isEmpty);
  });

  testWidgets('finishing a game shows the winner dialog', (tester) async {
    await pumpGame(tester, size: 1);
    await tapLine(tester, const Line.horizontal(0, 0), 1); // P1
    await tapLine(tester, const Line.vertical(0, 0), 1); // P2
    await tapLine(tester, const Line.vertical(0, 1), 1); // P1
    await tapLine(tester, const Line.horizontal(1, 0), 1); // P2 captures

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Player 2 wins!'), findsOneWidget);
    expect(find.text('Play Again'), findsOneWidget);
  });
}