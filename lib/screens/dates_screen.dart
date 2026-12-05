import 'package:flutter/material.dart';

import '../app_data.dart';
import '../date_utils.dart';
import '../models.dart';
import '../widgets/error_view.dart';

/// Daftar tanggal penting dengan hitung mundur. Tombol tambah ada di HomeShell.
class DatesScreen extends StatelessWidget {
  const DatesScreen({super.key, required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        if (data.loading && data.dates.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (data.error != null && data.dates.isEmpty) {
          return ErrorView(message: data.error!, onRetry: data.load);
        }

        final items = data.upcoming(dateOnly(DateTime.now()));
        return RefreshIndicator(
          onRefresh: data.load,
          child: items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(48),
                      child: Text(
                        'Belum ada tanggal penting.\nKetuk tombol + untuk menambah.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: items.length,
                  itemBuilder: (context, i) => _DateTile(
                    upcoming: items[i],
                    onTap: () => showDateForm(context, data, existing: items[i].item),
                  ),
                ),
        );
      },
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({required this.upcoming, required this.onTap});

  final UpcomingDate upcoming;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final u = upcoming;
    final past = u.daysLeft < 0;
    final subtitle = u.ordinal == null
        ? formatDate(u.occurrence)
        : '${formatDate(u.occurrence)} · ke-${u.ordinal}';
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(
          u.item.repeatsYearly ? Icons.cake_outlined : Icons.event,
          color: past ? theme.disabledColor : theme.colorScheme.primary,
        ),
        title: Text(u.item.title),
        subtitle: Text(subtitle),
        trailing: Text(
          countdownLabel(u.daysLeft),
          style: theme.textTheme.titleSmall?.copyWith(
            color: past ? theme.disabledColor : theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Lembar isian untuk menambah atau mengubah tanggal penting.
Future<void> showDateForm(
  BuildContext context,
  AppData data, {
  ImportantDate? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _DateForm(data: data, existing: existing),
  );
}

class _DateForm extends StatefulWidget {
  const _DateForm({required this.data, this.existing});

  final AppData data;
  final ImportantDate? existing;

  @override
  State<_DateForm> createState() => _DateFormState();
}

class _DateFormState extends State<_DateForm> {
  late final TextEditingController _title =
      TextEditingController(text: widget.existing?.title ?? '');
  late DateTime _date = widget.existing?.date ?? dateOnly(DateTime.now());
  late bool _repeats = widget.existing?.repeatsYearly ?? true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Judul tidak boleh kosong.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.data.saveDate(ImportantDate(
        id: widget.existing?.id,
        title: title,
        date: _date,
        repeatsYearly: _repeats,
      ));
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Gagal menyimpan. Periksa koneksi internet.';
        });
      }
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tanggal ini?'),
        content: Text(widget.existing!.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.data.deleteDate(widget.existing!.id!);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Gagal menghapus. Periksa koneksi internet.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            editing ? 'Ubah tanggal penting' : 'Tanggal penting baru',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Judul'),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tanggal'),
            subtitle: Text(formatDate(_date)),
            trailing: const Icon(Icons.calendar_month_outlined),
            onTap: _busy ? null : _pickDate,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Ulangi setiap tahun'),
            value: _repeats,
            onChanged: _busy ? null : (v) => setState(() => _repeats = v),
          ),
          if (_error != null) ...[
            const SizedBox(height: 4),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Simpan'),
          ),
          if (editing)
            TextButton(
              onPressed: _busy ? null : _delete,
              child: const Text('Hapus'),
            ),
        ],
      ),
    );
  }
}
