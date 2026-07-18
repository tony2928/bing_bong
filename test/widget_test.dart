import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bing_bong/main.dart';

void main() {
  testWidgets('Bing Bong home renders core UI', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Bing Bong Oracle'), findsOneWidget);
    expect(find.text('Manten presionado 2 segundos'), findsOneWidget);
    expect(find.byIcon(Icons.settings_rounded), findsOneWidget);
  });
}
