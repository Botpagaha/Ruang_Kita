import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_data.dart';
import '../repository.dart';
import 'bucket_screen.dart';
import 'dates_screen.dart';
import 'home_screen.dart';

/// Kerangka layar utama dengan navigasi bawah: Beranda, Bucket list, Tanggal.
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
      BucketScreen(data: _data),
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
      floatingActionButton: _index == 0
          ? null
          : FloatingActionButton(
              tooltip: _index == 1 ? 'Tambah rencana' : 'Tambah tanggal penting',
              onPressed: () => _index == 1
                  ? showBucketForm(context, _data)
                  : showDateForm(context, _data),
              child: const Icon(Icons.add),
            ),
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
