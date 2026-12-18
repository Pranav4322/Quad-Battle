import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quad_battle/app.dart';

void main() {
  testWidgets('home shows title and navigates to Play', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: QuadBattleApp()));
    await tester.pumpAndSettle();

    expect(find.text('QUAD BATTLE'), findsOneWidget);

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();

    expect(find.text('Coming soon'), findsOneWidget);
  });
}