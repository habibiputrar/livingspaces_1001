import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:living_spaces_1001/models/product.dart';
import 'package:living_spaces_1001/screens/catalog_screen.dart';
import 'package:living_spaces_1001/services/product_service.dart';

void main() {
  testWidgets('search filters the loaded catalog without another request', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CatalogScreen(
            grid: false,
            loadProducts: () async {
              calls++;
              return const [
                Product(
                  id: 1,
                  title: 'Blue chair',
                  description: 'Furniture',
                  thumbnail: '',
                ),
                Product(
                  id: 2,
                  title: 'Table lamp',
                  description: 'Decor',
                  thumbnail: '',
                ),
              ];
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Blue chair'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'LAMP');
    await tester.pumpAndSettle();
    expect(find.text('Blue chair'), findsNothing);
    expect(find.text('Table lamp'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pumpAndSettle();
    expect(find.text('Blue chair'), findsOneWidget);
    expect(calls, 1);
  });

  testWidgets('retry replaces the failed request with a new one', (
    tester,
  ) async {
    var calls = 0;
    final response = Completer<List<Product>>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CatalogScreen(
            loadProducts: () async {
              if (++calls == 1) {
                throw const CatalogException('Katalog gagal dimuat.');
              }
              return response.future;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Katalog gagal dimuat.'), findsOneWidget);
    expect(calls, 1);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Katalog gagal dimuat.'), findsNothing);

    response.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada dekorasi di katalog.'), findsOneWidget);
    expect(calls, 2);
  });
}
