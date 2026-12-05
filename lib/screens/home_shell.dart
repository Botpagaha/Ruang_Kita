import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_data.dart';
import '../repository.dart';
import 'dates_screen.dart';
import 'home_screen.dart';

/// Kerangka layar utama dengan navigasi bawah.
/// Beranda dan Tanggal sudah aktif (tahap 2); Bucket list menyusul di tahap 3.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final AppData _data = AppData(Repository());
  int _index = 0;

  static const _titles = ['Ruang Kita', 'Bucket list', 'Tanggal penting'];

  @override
  void initState() {
    super.initState();
    _data.load();
  }

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  Future<void> _signOut() => Supabase.instance.client.auth.signOut();

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(data: _data),
      const _Placeholder(
        icon: Icons.checklist,
        text: 'Bucket list berdua\nakan tampil di sini (tahap 3).',
      ),
      DatesScreen(data: _data),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
          ),
        ],
      ),
      body: pages[_index],
      floatingActionButton: _index == 2
          ? FloatingActionButton(
              tooltip: 'Tambah tanggal penting',
              onPressed: () => showDateForm(context, _data),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Bucket list'),
          NavigationDestination(
              icon: Icon(Icons.cake_outlined), selectedIcon: Icon(Icons.cake), label: 'Tanggal'),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: color),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
