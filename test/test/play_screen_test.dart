import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quad_battle/app.dart';
import 'package:quad_battle/core/router/app_router.dart';
import 'package:quad_battle/features/game/ai/ai_player.dart';
import 'package:quad_battle/features/game/controller/game_config.dart';
import 'package:quad_battle/features/game/controller/game_controller.dart';
import 'package:quad_battle/features/game/widgets/game_board.dart';


Future<void> openPlay(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  // appRouter is a global, so reset it between tests.
  appRouter.go(AppRoutes.home);

  await tester.pumpWidget(const ProviderScope(child: QuadBattleApp()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Play'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the four mode cards and Start Game', (tester) async {
    await openPlay(tester);

    expect(find.text('Local Multiplayer'), findsOneWidget);
    expect(find.text('Play with AI'), findsOneWidget);
    expect(find.text('Online Multiplayer'), findsOneWidget);
    expect(find.text('Create Room'), findsOneWidget);
    expect(find.text('Start Game'), findsOneWidget);
    expect(find.text('6 × 6'), findsOneWidget);
  });

  testWidgets('difficulty only appears for Play with AI', (tester) async {
    await openPlay(tester);

    expect(find.text('Difficulty'), findsNothing);
    await tester.tap(find.text('Play with AI'));
    await tester.pumpAndSettle();
    expect(find.text('Difficulty'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
  });

  testWidgets('board size arrows cycle through all sizes', (tester) async {
    await openPlay(tester);

    await tester.tap(find.byKey(const Key('size_next')));
    await tester.pump();
    expect(find.text('8 × 8'), findsOneWidget);

    await tester.tap(find.byKey(const Key('size_next')));
    await tester.pump();
    expect(find.text('10 × 10'), findsOneWidget);

    await tester.tap(find.byKey(const Key('size_next'))); // wraps around
    await tester.pump();
    expect(find.text('4 × 4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('size_previous'))); // wraps back
    await tester.pump();
    expect(find.text('10 × 10'), findsOneWidget);
  });

  testWidgets('Start Game saves the config and opens the game route',
      (tester) async {
    await openPlay(tester);

    await tester.tap(find.text('Play with AI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hard'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('size_next'))); // 6 -> 8
    await tester.pump();
    await tester.tap(find.text('Start Game'));
    await tester.pumpAndSettle();

    final container =
        ProviderScope.containerOf(tester.element(find.byType(QuadBattleApp)));
    final config = container.read(gameConfigProvider);
    expect(config.mode, GameMode.vsAi);
    expect(config.boardSize, 8);
    expect(config.difficulty, AiDifficulty.hard);
    expect(config.playerNames, ['You', 'Computer']);

        expect(find.byType(GameBoard), findsOneWidget); // placeholder for now
  });

  testWidgets('Online Multiplayer opens its placeholder', (tester) async {
    await openPlay(tester);

    await tester.tap(find.text('Online Multiplayer'));
    await tester.pumpAndSettle();
    expect(find.text('Online Lobby'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);
  });
}