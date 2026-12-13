import 'package:flutter_test/flutter_test.dart';
import 'package:living_spaces_1001/services/product_service.dart';

void main() {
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
