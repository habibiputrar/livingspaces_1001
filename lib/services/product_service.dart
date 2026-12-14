import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class CatalogException implements Exception {
  const CatalogException(this.message);
  final String message;
}

class ProductService {
  const ProductService([this._client]);
  final http.Client? _client;
  Future<List<Product>> fetchProducts() async {
    final results = await Future.wait([
      _category('home-decoration'),
      _category('furniture'),
      _category('kitchen-accessories'),
    ]);
    return {
      for (final product in results.expand((items) => items))
        product.id: product,
    }.values.toList();
  }

  Future<List<Product>> _category(String category) async {
    final data = await _request(
      'GET',
      '/products/category/$category',
      query: {'limit': '0'},
    );
    return parseProducts(jsonEncode(data));
  }

  Future<Product> add(Product product) async {
    final data = await _request('POST', '/products/add', body: _body(product));
    return Product.fromJson(data);
  }

  Future<Product> update(Product product) async {
    final data = await _request(
      'PUT',
      '/products/${product.id}',
      body: _body(product),
    );
    return Product.fromJson(data);
  }

  Future<void> delete(int id) async {
    final data = await _request('DELETE', '/products/$id');
    if (data['isDeleted'] != true) {
      throw const CatalogException('Penghapusan belum dikonfirmasi server.');
    }
  }

  Map<String, dynamic> _body(Product product) => {
    'title': product.title,
    'description': product.description,
    'thumbnail': product.thumbnail,
    'category': 'home-decoration',
  };

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final client = _client ?? http.Client();
    try {
      final request = http.Request(
        method,
        Uri.https('dummyjson.com', path, query),
      );
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw CatalogException(
          'Permintaan gagal (HTTP ${response.statusCode}).',
        );
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) throw const FormatException();
      return data;
    } on TimeoutException {
      throw const CatalogException('Koneksi terlalu lama. Coba lagi.');
    } on http.ClientException {
      throw const CatalogException('Periksa koneksi internet dan coba lagi.');
    } on FormatException {
      throw const CatalogException('Format data server tidak valid.');
    } finally {
      if (_client == null) client.close();
    }
  }

  static List<Product> parseProducts(String body) {
    final data = jsonDecode(body);
    if (data is! Map<String, dynamic> || data['products'] is! List) {
      throw const FormatException('Daftar produk tidak ditemukan.');
    }
    return (data['products'] as List).map((item) {
      if (item is! Map<String, dynamic>) throw const FormatException();
      return Product.fromJson(item);
    }).toList();
  }
}
