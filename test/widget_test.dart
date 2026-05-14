import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_versao_otimizada/main.dart';

void main() {
  testWidgets('HomePage exibe os dois itens de navegação', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Lista BOA (ListView.builder)'), findsOneWidget);
    expect(find.text('Grid BOM (GridView.builder)'), findsOneWidget);
  });

  testWidgets('Navegar para OptimizedListPage abre a página correta', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Lista BOA (ListView.builder)'));
    await tester.pumpAndSettle();

    expect(find.text('BOA — ListView.builder'), findsOneWidget);
  });

  testWidgets('Navegar para OptimizedGridPage abre a página correta', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Grid BOM (GridView.builder)'));
    await tester.pumpAndSettle();

    expect(find.text('BOA — GridView.builder'), findsOneWidget);
  });
}
