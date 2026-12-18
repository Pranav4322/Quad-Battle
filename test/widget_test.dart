import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quad_battle/main.dart';

void main() {
  testWidgets('shows Quad Battle title', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: QuadBattleApp()));
    expect(find.text('QUAD BATTLE'), findsOneWidget);
  });
}