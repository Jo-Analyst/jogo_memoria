import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_memoria/models/card_model.dart';
import 'package:jogo_memoria/widgets/memory_card.dart';

void main() {
  testWidgets('vira a carta quando o mesmo modelo muda para face up', (
    tester,
  ) async {
    final card = CardModel(id: 0, pairId: 0, symbol: '🐶');

    Widget buildCard() {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 100,
              height: 128,
              child: MemoryCardWidget(card: card, enabled: true, onTap: () {}),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(buildCard());
    expect(find.text('🐶'), findsNothing);

    card.isFaceUp = true;
    await tester.pumpWidget(buildCard());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('🐶'), findsOneWidget);
  });
}
