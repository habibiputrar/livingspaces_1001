import 'package:flutter/material.dart';

import '../models/product.dart';

Future<Product?> editProduct(BuildContext context, {Product? product}) =>
    showDialog<Product>(context: context, builder: (_) => _Editor(product));

class _Editor extends StatefulWidget {
  const _Editor(this.product);
  final Product? product;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.product?.title);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late final _image = TextEditingController(text: widget.product?.thumbnail);
  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.product == null ? 'Tambah dekorasi' : 'Ubah dekorasi'),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Simulasi API. Perubahan katalog berlaku selama sesi ini.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (value) =>
                    (value?.trim().isEmpty ?? true) ? 'Masukkan nama.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Masukkan deskripsi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _image,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL gambar HTTPS',
                ),
                validator: (value) {
                  final uri = Uri.tryParse(value?.trim() ?? '');
                  return uri == null ||
                          uri.scheme != 'https' ||
                          uri.host.isEmpty
                      ? 'Masukkan URL HTTPS yang valid.'
                      : null;
                },
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(
        onPressed: () {
          if (!_form.currentState!.validate()) return;
          Navigator.pop(
            context,
            Product(
              id: widget.product?.id ?? -1,
              title: _title.text.trim(),
              description: _description.text.trim(),
              thumbnail: _image.text.trim(),
            ),
          );
        },
        child: const Text('Simpan'),
      ),
    ],
  );
}
