import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/collection_provider.dart';
import '../widgets/content_widgets.dart';

void openProductDetail(BuildContext context, Product product, String heroTag) {
  Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) => DetailScreen(product: product, heroTag: heroTag),
    ),
  );
}

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.product, required this.heroTag});

  final Product product;
  final String heroTag;

  Future<void> _toggle(BuildContext context, bool saved) async {
    final collection = context.read<CollectionProvider>();
    final success = saved
        ? await collection.remove(product.id)
        : await collection.save(product);
    if (context.mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved ? 'Dekorasi gagal dihapus.' : 'Dekorasi gagal disimpan.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionProvider>();
    final saved = collection.contains(product.id);
    final pending = collection.busy(product.id);
    final enabled = collection.ready && !collection.loading && !pending;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Kembali'),
        titleSpacing: 0,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            SizedBox(
              height: 258,
              child: GestureDetector(
                onDoubleTap: enabled && !saved
                    ? () => _toggle(context, false)
                    : null,
                child: ProductPhoto(url: product.thumbnail, heroTag: heroTag),
              ),
            ),
            const SizedBox(height: 20),
            PageHeading(product.title),
            const SizedBox(height: 16),
            Text('Deskripsi', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(product.description),
            const SizedBox(height: 24),
            if (collection.loadFailed && !collection.ready)
              ContentMessage('Koleksi gagal dimuat.', onRetry: collection.load)
            else
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: SizedBox(
                  key: ValueKey(saved),
                  width: double.infinity,
                  child: saved
                      ? OutlinedButton.icon(
                          onPressed: enabled
                              ? () => _toggle(context, true)
                              : null,
                          icon: pending
                              ? const _ProgressIcon()
                              : const Icon(Icons.bookmark_remove_outlined),
                          label: const Text('Hapus dari koleksi'),
                        )
                      : FilledButton.icon(
                          onPressed: enabled
                              ? () => _toggle(context, false)
                              : null,
                          icon: pending || collection.loading
                              ? const _ProgressIcon()
                              : const Icon(Icons.bookmark_add_outlined),
                          label: const Text('Simpan ke koleksi'),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProgressIcon extends StatelessWidget {
  const _ProgressIcon();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
}
