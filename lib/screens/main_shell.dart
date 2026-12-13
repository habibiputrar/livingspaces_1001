import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

import '../services/product_service.dart';
import 'catalog_screen.dart';
import 'collection_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onSignOut, this.email});

  final Future<void> Function() onSignOut;
  final String? email;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: IndexedStack(
        index: _tab,
        children: [
          CatalogScreen(
            loadProducts: const ProductService().fetchProducts,
            grid: context.watch<ThemeProvider>().grid,
          ),
          const CollectionScreen(),
          SettingsScreen(onSignOut: widget.onSignOut, email: widget.email),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (index) => setState(() => _tab = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view_outlined),
          label: 'Katalog',
        ),
        NavigationDestination(
          icon: Icon(Icons.bookmark_border),
          label: 'Koleksi',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          label: 'Pengaturan',
        ),
      ],
    ),
  );
}
