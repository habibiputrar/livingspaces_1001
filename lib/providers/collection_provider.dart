import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/collection_store.dart';

class CollectionProvider extends ChangeNotifier {
  CollectionProvider(this._store, this._uid);

  final CollectionStore _store;
  final String _uid;
  final Map<int, Product> _items = {};
  final Set<int> _pending = {};

  bool _disposed = false;
  bool _loading = false;
  bool _loadFailed = false;
  bool _ready = false;

  List<Product> get items => List.unmodifiable(_items.values);
  bool get loading => _loading;
  bool get loadFailed => _loadFailed;
  bool get ready => _ready;

  bool contains(int id) => _items.containsKey(id);
  bool busy(int id) => _pending.contains(id);

  Future<void> load() async {
    if (_disposed || _loading || _pending.isNotEmpty) return;
    _loading = true;
    _loadFailed = false;
    notifyListeners();
    try {
      final items = await _store.load(_uid);
      if (_disposed) return;
      _items
        ..clear()
        ..addEntries(items.map((item) => MapEntry(item.id, item)));
      _ready = true;
    } catch (_) {
      _loadFailed = true;
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> save(Product product) => _update(product.id, () async {
    await _store.save(_uid, product);
    if (_disposed) return;
    final previous = Map<int, Product>.of(_items);
    _items
      ..clear()
      ..[product.id] = product
      ..addEntries(previous.entries.where((entry) => entry.key != product.id));
  });

  Future<bool> remove(int id) => _update(id, () async {
    await _store.remove(_uid, id);
    if (!_disposed) _items.remove(id);
  });

  Future<bool> _update(int id, Future<void> Function() operation) async {
    if (_disposed || !_ready || _loading || !_pending.add(id)) return false;
    notifyListeners();
    try {
      await operation();
      return !_disposed;
    } catch (_) {
      return false;
    } finally {
      _pending.remove(id);
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _items.clear();
    super.dispose();
  }
}
