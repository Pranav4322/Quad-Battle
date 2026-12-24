import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quad_battle/app.dart';
import 'package:quad_battle/core/router/app_router.dart';

Future<void> openHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  appRouter.go(AppRoutes.home); // appRouter is global, so reset it
  await tester.pumpWidget(const ProviderScope(child: QuadBattleApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows logo, profile header and every menu button',
      (tester) async {
    await openHome(tester);

    expect(find.text('QUAD'), findsOneWidget);
    expect(find.text('BATTLE'), findsOneWidget);
    expect(find.text('Think • Connect • Win'), findsOneWidget);
    expect(find.text('Player'), findsOneWidget);
    expect(find.text('Lv. 1'), findsOneWidget);

    for (final label in [
      'Play',
      'Multiplayer',
      'Online',
      'Create Room',
      'Themes',
      'Profile',
      'Daily Reward',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.byTooltip('Leaderboard'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
  });

  testWidgets('menu buttons open their screens', (tester) async {
    await openHome(tester);

    await tester.tap(find.text('Themes'));
    await tester.pumpAndSettle();
    expect(find.text('Themes & Backgrounds'), findsOneWidget);

    appRouter.go(AppRoutes.home);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Online'));
    await tester.pumpAndSettle();
    expect(find.text('Online Lobby'), findsOneWidget);
  });

  testWidgets('top bar icons open leaderboard and settings', (tester) async {
    await openHome(tester);

    await tester.tap(find.byTooltip('Leaderboard'));
    await tester.pumpAndSettle();
    expect(find.text('Leaderboard'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);

    appRouter.go(AppRoutes.home);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('profile header opens the profile', (tester) async {
    await openHome(tester);

    await tester.tap(find.text('Player'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon'), findsOneWidget);
  });

  testWidgets('daily reward explains it is not available yet', (tester) async {
    await openHome(tester);

    await tester.tap(find.text('Daily Reward'));
    await tester.pump();
    expect(
      find.text('Daily rewards are coming in a later update.'),
      findsOneWidget,
    );
  });

  testWidgets('small phone screens scroll instead of overflowing',
      (tester) async {
    tester.view.physicalSize = const Size(360, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    appRouter.go(AppRoutes.home);
    await tester.pumpWidget(const ProviderScope(child: QuadBattleApp()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsWidgets);
  });
}