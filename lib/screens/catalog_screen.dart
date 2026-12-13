import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/content_widgets.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.loadProducts});

  final Future<List<Product>> Function() loadProducts;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Product>> _products;

  @override
  void initState() {
    super.initState();
    _products = widget.loadProducts();
  }

  void _retry() {
    final nextRequest = widget.loadProducts();
    setState(() {
      _products = nextRequest;
    });
  }

  @override
  Widget build(BuildContext context) => NestedScrollView(
    headerSliverBuilder: (context, innerBoxIsScrolled) => const [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrandLogo(horizontal: true),
              SizedBox(height: 12),
              PageHeading(
                'Katalog',
                subtitle: 'Dekorasi untuk ruang pilihanmu',
              ),
            ],
          ),
        ),
      ),
    ],
    body: FutureBuilder<List<Product>>(
      future: _products,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ContentMessage(switch (snapshot.error) {
            CatalogException(:final message) => message,
            _ => 'Katalog gagal dimuat.',
          }, onRetry: _retry);
        }
        final products = snapshot.requireData;
        if (products.isEmpty) {
          return const ContentMessage('Belum ada dekorasi di katalog.');
        }
        return GridView.builder(
          key: const PageStorageKey('catalog-grid'),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent:
                132 + 2 * MediaQuery.textScalerOf(context).scale(24),
          ),
          itemCount: products.length,
          itemBuilder: (context, index) => _ProductCard(products[index]),
        );
      },
    ),
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final heroTag = 'catalog-${product.id}';
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surface,
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => openProductDetail(context, product, heroTag),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ProductPhoto(url: product.thumbnail, heroTag: heroTag),
              ),
              const SizedBox(height: 8),
              Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
