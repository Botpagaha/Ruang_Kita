import 'package:flutter/material.dart';

/// Layar pesan pembuka layar penuh. Muncul sekali per akun saat pertama masuk,
/// dan bisa dibuka lagi dari ikon surat di Beranda.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.message, this.onContinue});

  final String message;

  /// Dipanggil saat tombol ditekan (mis. menandai pesan sudah dibaca).
  /// Galat di sini diabaikan supaya tombol selalu bisa menutup layar.
  final Future<void> Function()? onContinue;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _busy = false;

  Future<void> _continue() async {
    setState(() => _busy = true);
    try {
      await widget.onContinue?.call();
    } catch (_) {}
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite, size: 64, color: theme.colorScheme.primary),
                        const SizedBox(height: 12),
                        Text(
                          'Ruang Kita',
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          widget.message,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              FilledButton(
                onPressed: _busy ? null : _continue,
                child: const Text('Masuk ke Ruang Kita'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
