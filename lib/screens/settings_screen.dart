import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/collection_provider.dart';
import '../widgets/content_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.onSignOut, this.email});

  final Future<void> Function() onSignOut;
  final String? email;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await widget.onSignOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal keluar. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final design = Theme.of(context);
    final collection = context.watch<CollectionProvider>();
    return ListView(
      key: const PageStorageKey('settings'),
      padding: const EdgeInsets.all(20),
      children: [
        const PageHeading('Pengaturan'),
        const SizedBox(height: 24),
        if (widget.email != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.account_circle_outlined),
            title: Text(widget.email!),
            subtitle: const Text('Akun yang sedang masuk'),
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Tampilan grid'),
          subtitle: const Text('Katalog ditampilkan dalam dua kolom'),
          value: theme.grid,
          onChanged: theme.saving
              ? null
              : (value) async {
                  final success = await theme.setGrid(value);
                  if (!success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tampilan gagal disimpan.')),
                    );
                  }
                },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.delete_sweep_outlined),
          title: const Text('Hapus semua koleksi'),
          subtitle: Text('${collection.items.length} dekorasi tersimpan'),
          enabled:
              collection.ready &&
              !collection.loading &&
              !collection.clearing &&
              collection.items.isNotEmpty,
          onTap: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Hapus semua koleksi?'),
                content: const Text(
                  'Seluruh koleksi akun ini di perangkat akan dihapus.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Batal'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Hapus semua'),
                  ),
                ],
              ),
            );
            if (confirmed != true || !context.mounted) return;
            final success = await collection.clear();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  success
                      ? 'Koleksi berhasil dihapus.'
                      : 'Koleksi gagal dihapus.',
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text('TAMPILAN', style: design.textTheme.labelMedium),
        const SizedBox(height: 8),
        Card(
          color: design.colorScheme.surface,
          margin: EdgeInsets.zero,
          elevation: 0,
          child: SwitchListTile(
            title: const Text('Mode gelap'),
            subtitle: const Text('Gunakan tampilan gelap'),
            value: theme.isDark,
            onChanged: theme.saving
                ? null
                : (dark) async {
                    if (!await theme.setDark(dark) && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pengaturan tema gagal disimpan.'),
                        ),
                      );
                    }
                  },
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: design.colorScheme.error,
          ),
          onPressed: _signingOut ? null : _signOut,
          icon: _signingOut
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.logout),
          label: const Text('Keluar'),
        ),
      ],
    );
  }
}
