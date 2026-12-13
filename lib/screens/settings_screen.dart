import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../widgets/content_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.onSignOut});

  final Future<void> Function() onSignOut;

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
    return ListView(
      key: const PageStorageKey('settings'),
      padding: const EdgeInsets.all(20),
      children: [
        const PageHeading('Pengaturan'),
        const SizedBox(height: 24),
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
