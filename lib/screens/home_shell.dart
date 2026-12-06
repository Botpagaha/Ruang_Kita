import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_data.dart';
import '../models.dart';
import '../repository.dart';
import 'bucket_screen.dart';
import 'dates_screen.dart';
import 'home_screen.dart';
import 'welcome_screen.dart';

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
    _start();
  }

  Future<void> _start() async {
    await _data.load();
    if (!mounted) return;
    // Pesan pembuka tampil otomatis sekali per akun, dan hanya jika sudah diisi.
    if (_data.error == null &&
        !_data.welcomeSeen &&
        isRealWelcomeMessage(_data.welcomeMessage)) {
      await _showWelcome(markSeen: true);
    }
  }

  Future<void> _showWelcome({required bool markSeen}) {
    final text = _data.welcomeMessage?.trim() ?? '';
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => WelcomeScreen(
          message: text.isEmpty ? 'Pesan pembuka belum diisi.' : text,
          onContinue: markSeen ? _data.markWelcomeSeen : null,
        ),
      ),
    );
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
          if (_index == 0)
            IconButton(
              tooltip: 'Pesan pembuka',
              icon: const Icon(Icons.mail_outline),
              onPressed: () => _showWelcome(markSeen: false),
            ),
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
