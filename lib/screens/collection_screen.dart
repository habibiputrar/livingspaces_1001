import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/collection_provider.dart';
import '../widgets/content_widgets.dart';
import 'detail_screen.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionProvider>();
    final items = collection.items;
    final theme = Theme.of(context);
    return CustomScrollView(
      key: const PageStorageKey('collection'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeading(
                  'Koleksi',
                  subtitle: 'Dekorasi yang kamu simpan',
                ),
                if (items.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Geser item ke kiri untuk menghapus',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (collection.loading)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (collection.loadFailed)
          SliverFillRemaining(
            hasScrollBody: false,
            child: ContentMessage(
              'Koleksi gagal dimuat.',
              onRetry: collection.load,
            ),
          )
        else if (items.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: ContentMessage('Belum ada dekorasi yang disimpan.'),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            sliver: SliverList.separated(
              itemCount: items.length,
              itemBuilder: (context, index) => _CollectionTile(
                key: ValueKey(items[index].id),
                product: items[index],
              ),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
            ),
          ),
      ],
    );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionProvider>();
    final colors = Theme.of(context).colorScheme;
    final heroTag = 'collection-${product.id}';
    return Dismissible(
      key: ValueKey(product.id),
      direction: collection.busy(product.id)
          ? DismissDirection.none
          : DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      confirmDismiss: (_) async {
        final removed = await collection.remove(product.id);
        if (!removed && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dekorasi gagal dihapus.')),
          );
        }
        return removed;
      },
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: colors.surface,
        child: ListTile(
          minTileHeight: 76,
          leading: SizedBox.square(
            dimension: 52,
            child: ProductPhoto(url: product.thumbnail, heroTag: heroTag),
          ),
          title: Text(product.title),
          subtitle: const Text('Lihat detail'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => openProductDetail(context, product, heroTag),
        ),
      ),
    );
  }
}
