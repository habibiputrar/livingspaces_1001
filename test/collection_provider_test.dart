import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:living_spaces_1001/models/product.dart';
import 'package:living_spaces_1001/providers/collection_provider.dart';
import 'package:living_spaces_1001/screens/collection_screen.dart';
import 'package:living_spaces_1001/services/collection_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:living_spaces_1001/providers/theme_provider.dart';

const product = Product(
  id: 43,
  title: 'Swing',
  description: 'Decorative swing',
  thumbnail: '',
);

void main() {
  test('notes and usage survive reload and remain isolated by UID', () async {
    final store = _MemoryStore();
    final a = CollectionProvider(store, 'a');
    final b = CollectionProvider(store, 'b');
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    await a.load();
    await b.load();
    await a.save(product);
    await b.save(product);
    expect(await a.updateNote(product.id, 'Ruang tamu'), isTrue);
    expect(await a.incrementUse(product.id), isTrue);
    await a.load();
    await b.load();
    expect(a.note(product.id), 'Ruang tamu');
    expect(a.useCount(product.id), 1);
    expect(b.note(product.id), '');
    expect(b.useCount(product.id), 0);
  });

  test(
    'clear preserves another account and failed clear keeps state',
    () async {
      final store = _MemoryStore();
      final a = CollectionProvider(store, 'a');
      final b = CollectionProvider(store, 'b');
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      await a.load();
      await b.load();
      await a.save(product);
      await b.save(product);
      final write = Completer<void>();
      store.pendingWrite = write;
      final clear = a.clear();
      expect(a.items, [product]);
      expect(await a.save(product), isFalse);
      write.completeError(StateError('Disk failed'));
      expect(await clear, isFalse);
      expect(a.items, [product]);
      store.pendingWrite = null;
      expect(await a.clear(), isTrue);
      expect(a.items, isEmpty);
      expect(await store.contains('b', product.id), isTrue);
      expect(b.items, [product]);
    },
  );

  testWidgets(
    'swipe keeps the tile after a failed delete and removes it after success',
    (tester) async {
      final store = _MemoryStore();
      final collection = CollectionProvider(store, 'a');
      addTearDown(collection.dispose);
      await collection.load();
      await collection.save(product);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final settings = ThemeProvider(preferences);
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: collection,
            child: ChangeNotifierProvider.value(
              value: settings,
              child: const Scaffold(body: CollectionScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final failedDelete = Completer<void>();
      store.pendingWrite = failedDelete;
      await tester.fling(
        find.byWidgetPredicate(
          (widget) =>
              widget is Dismissible && widget.key == ValueKey(product.id),
        ),
        const Offset(-700, 0),
        1200,
      );
      await tester.pumpAndSettle();
      expect(collection.items, [product]);
      failedDelete.completeError(StateError('Storage delete failed'));
      await tester.pumpAndSettle();
      expect(find.text(product.title), findsOneWidget);
      expect(find.text('Dekorasi gagal dihapus.'), findsOneWidget);

      store.pendingWrite = null;
      await tester.fling(
        find.byWidgetPredicate(
          (widget) =>
              widget is Dismissible && widget.key == ValueKey(product.id),
        ),
        const Offset(-700, 0),
        1200,
      );
      await tester.pumpAndSettle();
      expect(find.text(product.title), findsNothing);
      expect(find.text('Belum ada dekorasi yang disimpan.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('deduplicates items and isolates account state', () async {
    final store = _MemoryStore();
    final accountA = CollectionProvider(store, 'a');
    final accountB = CollectionProvider(store, 'b');
    addTearDown(accountA.dispose);
    addTearDown(accountB.dispose);
    await accountA.load();
    await accountB.load();

    expect(await accountA.save(product), isTrue);
    expect(await accountA.save(product), isTrue);
    expect(accountA.items, [product]);
    await accountB.load();
    expect(accountB.items, isEmpty);
    expect(await accountB.remove(product.id), isTrue);
    expect(await store.contains('a', product.id), isTrue);
    expect(await accountB.save(product), isTrue);

    expect(await accountA.remove(product.id), isTrue);
    expect(await store.contains('b', product.id), isTrue);
    expect(accountA.items, isEmpty);
    expect(accountB.items, [product]);
  });

  test('publishes changes only after successful writes', () async {
    final store = _MemoryStore();
    final collection = CollectionProvider(store, 'a');
    addTearDown(collection.dispose);
    await collection.load();
    final pendingWrite = Completer<void>();
    store.pendingWrite = pendingWrite;

    final save = collection.save(product);
    expect(collection.busy(product.id), isTrue);
    expect(collection.items, isEmpty);
    expect(await collection.save(product), isFalse);
    pendingWrite.completeError(StateError('Storage write failed'));
    expect(await save, isFalse);
    expect(collection.items, isEmpty);
    expect(collection.busy(product.id), isFalse);

    store.pendingWrite = null;
    expect(await collection.save(product), isTrue);
    final pendingDelete = Completer<void>();
    store.pendingWrite = pendingDelete;
    final remove = collection.remove(product.id);
    expect(collection.items, [product]);
    pendingDelete.completeError(StateError('Storage delete failed'));
    expect(await remove, isFalse);
    expect(collection.items, [product]);
  });

  test('discards a load that completes after logout', () async {
    final store = _MemoryStore();
    await store.save('a', product);
    final pendingLoad = Completer<void>();
    store.pendingLoad = pendingLoad;
    final accountA = CollectionProvider(store, 'a');
    final load = accountA.load();
    accountA.dispose();
    final accountB = CollectionProvider(store, 'b');
    addTearDown(accountB.dispose);
    final newLoad = accountB.load();

    pendingLoad.complete();
    await load;
    await newLoad;
    expect(accountA.items, isEmpty);
    expect(accountB.items, isEmpty);
  });
}

class _MemoryStore implements CollectionStore {
  @override
  Future<Map<int, (String, int)>> metadata(String uid) async =>
      Map.of(_metadata[uid] ?? {});
  @override
  Future<void> updateNote(String uid, int id, String note) async {
    await pendingWrite?.future;
    final account = _metadata.putIfAbsent(uid, () => {});
    account[id] = (note, account[id]?.$2 ?? 0);
  }

  @override
  Future<void> incrementUse(String uid, int id) async {
    await pendingWrite?.future;
    final account = _metadata.putIfAbsent(uid, () => {});
    account[id] = (account[id]?.$1 ?? '', (account[id]?.$2 ?? 0) + 1);
  }

  @override
  Future<void> clear(String uid) async {
    await pendingWrite?.future;
    _accounts.remove(uid);
  }

  final _metadata = <String, Map<int, (String, int)>>{};
  final _accounts = <String, Map<int, Product>>{};
  Completer<void>? pendingWrite;
  Completer<void>? pendingLoad;

  @override
  Future<List<Product>> load(String uid) async {
    await pendingLoad?.future;
    return _accounts[uid]?.values.toList() ?? [];
  }

  @override
  Future<void> save(String uid, Product item) async {
    await pendingWrite?.future;
    _accounts.putIfAbsent(uid, () => {})[item.id] = item;
  }

  @override
  Future<bool> contains(String uid, int productId) async =>
      _accounts[uid]?.containsKey(productId) ?? false;

  @override
  Future<void> remove(String uid, int productId) async {
    await pendingWrite?.future;
    _accounts[uid]?.remove(productId);
  }
}
