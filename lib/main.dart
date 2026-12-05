import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.isConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  runApp(const RuangKitaApp());
}

class RuangKitaApp extends StatelessWidget {
  const RuangKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ruang Kita',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: AppConfig.isConfigured ? const AuthGate() : const _MissingConfig(),
    );
  }
}

/// Menampilkan login jika belum masuk, atau layar utama jika sudah.
/// Sesi disimpan otomatis oleh Supabase, jadi tidak perlu login ulang tiap dibuka.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, _) {
        return auth.currentSession == null
            ? const LoginScreen()
            : const HomeShell();
      },
    );
  }
}

class _MissingConfig extends StatelessWidget {
  const _MissingConfig();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'SUPABASE_URL dan SUPABASE_ANON_KEY belum diisi.\n'
            'Jalankan dengan --dart-define, lihat README.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
