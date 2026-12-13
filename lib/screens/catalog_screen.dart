import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/content_widgets.dart';
import 'detail_screen.dart';
import 'product_editor.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.loadProducts,
    this.grid = true,
  });
  final Future<List<Product>> Function() loadProducts;
  final bool grid;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Product>> _products;
  final _service = const ProductService();
  final _search = TextEditingController();
  final Map<int, Product> _changes = {};
  final Set<int> _deleted = {};
  bool _working = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _products = widget.loadProducts();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _retry() {
    final request = widget.loadProducts();
    setState(() {
      _products = request;
    });
  }

  Future<void> _edit([Product? original]) async {
    final product = await editProduct(context, product: original);
    if (product == null || !mounted || _working) return;
    setState(() => _working = true);
    try {
      Product updated;
      if (original == null) {
        final response = await _service.add(product);
        updated = Product(
          id: -DateTime.now().microsecondsSinceEpoch,
          title: response.title,
          description: response.description,
          thumbnail: response.thumbnail,
        );
      } else if (original.id < 0) {
        updated = product;
      } else {
        updated = await _service.update(product);
      }
      if (!mounted) return;
      setState(() => _changes[updated.id] = updated);
      _message('Simulasi berhasil. Perubahan berlaku selama sesi katalog ini.');
    } catch (error) {
      if (mounted) {
        _message(
          error is CatalogException ? error.message : 'Perubahan gagal.',
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _delete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus dari katalog?'),
        content: Text(
          'Simulasi penghapusan "${product.title}". Koleksi tersimpan tetap tersedia.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _working) return;
    setState(() => _working = true);
    try {
      if (product.id >= 0) await _service.delete(product.id);
      if (!mounted) return;
      setState(() {
        _deleted.add(product.id);
        _changes.remove(product.id);
      });
      _message('Item dihapus dari sesi katalog ini.');
    } catch (error) {
      if (mounted) {
        _message(
          error is CatalogException ? error.message : 'Penghapusan gagal.',
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _message(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BrandLogo(horizontal: true),
            Row(
              children: [
                const Expanded(
                  child: PageHeading(
                    'Katalog',
                    subtitle: 'Dekorasi dan furnitur untuk ruangmu',
                  ),
                ),
                IconButton(
                  onPressed: _working ? null : () => _edit(),
                  tooltip: 'Tambah dekorasi',
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: 'Cari dekorasi atau furnitur',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
            if (_working) const LinearProgressIndicator(),
          ],
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Product>>(
          future: _products,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ContentMessage(
                snapshot.error is CatalogException
                    ? (snapshot.error as CatalogException).message
                    : 'Katalog gagal dimuat.',
                onRetry: _retry,
              );
            }
            final all =
                <int, Product>{
                      for (final product in snapshot.requireData)
                        product.id: product,
                      ..._changes,
                    }.values
                    .where((product) => !_deleted.contains(product.id))
                    .toList();
            final products = all
                .where(
                  (product) => '${product.title} ${product.description}'
                      .toLowerCase()
                      .contains(_query),
                )
                .toList();
            if (products.isEmpty) {
              return ContentMessage(
                _query.isEmpty
                    ? 'Belum ada dekorasi di katalog.'
                    : 'Tidak ada dekorasi yang cocok.',
              );
            }
            Widget item(BuildContext context, int index) {
              final product = products[index];
              final tag = 'catalog-${product.id}';
              final menu = PopupMenuButton<String>(
                enabled: !_working,
                tooltip: 'Kelola ${product.title}',
                onSelected: (action) =>
                    action == 'edit' ? _edit(product) : _delete(product),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Ubah')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              );
              if (!widget.grid) {
                return Card(
                  elevation: 0,
                  child: ListTile(
                    leading: SizedBox.square(
                      dimension: 56,
                      child: ProductPhoto(url: product.thumbnail, heroTag: tag),
                    ),
                    title: Text(product.title),
                    trailing: menu,
                    onTap: () => openProductDetail(context, product, tag),
                  ),
                );
              }
              return Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => openProductDetail(context, product, tag),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ProductPhoto(
                            url: product.thumbnail,
                            heroTag: tag,
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            menu,
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('${products.length} dari ${all.length} item'),
                  ),
                ),
                Expanded(
                  child: widget.grid
                      ? GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent:
                                    156 +
                                    2 *
                                        MediaQuery.textScalerOf(context)
                                            .scale(24),
                              ),
                          itemCount: products.length,
                          itemBuilder: item,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          itemCount: products.length,
                          itemBuilder: item,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    ],
  );
}
