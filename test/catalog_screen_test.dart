import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:living_spaces_1001/models/product.dart';
import 'package:living_spaces_1001/screens/catalog_screen.dart';
import 'package:living_spaces_1001/services/product_service.dart';

void main() {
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
