import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class CatalogException implements Exception {
  const CatalogException(this.message);

  final String message;
}

class ProductService {
  const ProductService();

  static final _endpoint = Uri.https(
    'dummyjson.com',
    '/products/category/home-decoration',
  );

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http
          .get(_endpoint)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw CatalogException(
          'Katalog gagal dimuat (HTTP ${response.statusCode}).',
        );
      }
      return parseProducts(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const CatalogException('Koneksi terlalu lama. Coba lagi.');
    } on http.ClientException {
      throw const CatalogException('Periksa koneksi internet dan coba lagi.');
    } on FormatException {
      throw const CatalogException('Format data katalog tidak valid.');
    }
  }

  static List<Product> parseProducts(String body) {
    final json = jsonDecode(body);
    if (json is! Map<String, dynamic> || json['products'] is! List) {
      throw const FormatException('Daftar produk tidak ditemukan.');
    }
    return (json['products'] as List)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Format produk tidak valid.');
          }
          return Product.fromJson(item);
        })
        .toList(growable: false);
  }
}
