import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:living_spaces_1001/models/product.dart';
import 'package:living_spaces_1001/services/product_service.dart';

void main() {
  test('fetches all three categories and deduplicates ids', () async {
    final paths = <String>[];
    final client = MockClient((request) async {
      paths.add(request.url.path);
      expect(request.url.queryParameters['limit'], '0');
      return http.Response(
        jsonEncode({
          'products': [
            {
              'id': 43,
              'title': 'Swing',
              'description': 'Decor',
              'thumbnail': '',
            },
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);
    final items = await ProductService(client).fetchProducts();
    expect(items.length, 1);
    expect(
      paths,
      containsAll([
        '/products/category/home-decoration',
        '/products/category/furniture',
        '/products/category/kitchen-accessories',
      ]),
    );
  });

  test(
    'sends product mutations and validates deletion acknowledgement',
    () async {
      final methods = <String>[];
      final client = MockClient((request) async {
        methods.add(request.method);
        if (request.method == 'DELETE') {
          return http.Response('{"isDeleted":true}', 200);
        }
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({...body, 'id': 43}), 200);
      });
      addTearDown(client.close);
      final service = ProductService(client);
      const product = Product(
        id: 43,
        title: 'Swing',
        description: 'Decor',
        thumbnail: '',
      );
      expect((await service.add(product)).title, 'Swing');
      expect((await service.update(product)).id, 43);
      await service.delete(43);
      expect(methods, ['POST', 'PUT', 'DELETE']);
    },
  );

  test('parses the DummyJSON products envelope', () {
    final items = ProductService.parseProducts('''
      {
        "products": [
          {"id":43,"title":"Decoration Swing","description":"Decorative swing",
           "thumbnail":"https://example.test/swing.webp","price":29}
        ],
        "total":1,"skip":0,"limit":1
      }
    ''');
    expect(items.single.id, 43);
    expect(items.single.title, 'Decoration Swing');
    expect(items.single.description, 'Decorative swing');
    expect(items.single.thumbnail, 'https://example.test/swing.webp');
  });

  test('distinguishes an empty catalog from an invalid response', () {
    expect(ProductService.parseProducts('{"products":[]}'), isEmpty);
    expect(
      () => ProductService.parseProducts('{"products":[{"id":"43"}]}'),
      throwsFormatException,
    );
  });
}
