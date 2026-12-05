import 'package:flutter/material.dart';

import '../app_data.dart';
import '../date_utils.dart';
import '../models.dart';
import '../widgets/error_view.dart';

IconData categoryIcon(String category) {
  switch (category) {
    case 'tempat':
      return Icons.place_outlined;
    case 'makanan':
      return Icons.restaurant_outlined;
    case 'film':
      return Icons.movie_outlined;
    default:
      return Icons.star_outline;
  }
}

/// Bucket list berdua. Tombol tambah ada di HomeShell.
class BucketScreen extends StatefulWidget {
  const BucketScreen({super.key, required this.data});

  final AppData data;

  @override
  State<BucketScreen> createState() => _BucketScreenState();
}

class _BucketScreenState extends State<BucketScreen> {
  bool _showDone = false;

  AppData get data => widget.data;

  Future<void> _toggle(BucketItem item, bool done) async {
    final today = dateOnly(DateTime.now());
    final messenger = ScaffoldMessenger.of(context);
    try {
      await data.setItemDone(item, done, today);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan. Periksa koneksi internet.')),
      );
      return;
    }
    if (!done || !mounted) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Ditandai terlaksana'),
        action: SnackBarAction(
          label: 'Tambah catatan',
          onPressed: () {
            if (mounted) {
              showBucketForm(context, data, existing: item.withDone(true, today));
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        if (data.loading && data.bucketItems.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (data.error != null && data.bucketItems.isEmpty) {
          return ErrorView(message: data.error!, onRetry: data.load);
        }

        final pending = data.itemsWhere(done: false);
        final finished = data.itemsWhere(done: true);
        final items = _showDone ? finished : pending;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: false, label: Text('Belum (${pending.length})')),
                  ButtonSegment(value: true, label: Text('Terlaksana (${finished.length})')),
                ],
                selected: {_showDone},
                onSelectionChanged: (s) => setState(() => _showDone = s.first),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: data.load,
                child: items.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(48),
                            child: Text(
                              _showDone
                                  ? 'Belum ada yang terlaksana.\nCentang rencana di tab Belum kalau sudah kalian lakukan.'
                                  : 'Belum ada rencana.\nKetuk tombol + untuk menambah.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                        itemCount: items.length,
                        itemBuilder: (context, i) => _ItemTile(
                          item: items[i],
                          onToggle: (done) => _toggle(items[i], done),
                          onTap: () => showBucketForm(context, data, existing: items[i]),
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.onToggle, required this.onTap});

  final BucketItem item;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = bucketCategoryLabels[item.category] ?? 'Lainnya';
    final done = item.done;
    final completed = item.completedAt;

    final lines = <String>[
      done && completed != null ? '$label · ${formatDate(completed)}' : label,
      if (done && (item.memoryNote?.isNotEmpty ?? false)) item.memoryNote!,
      if (!done && (item.notes?.isNotEmpty ?? false)) item.notes!,
    ];

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        leading: Checkbox(value: done, onChanged: (v) => onToggle(v ?? false)),
        title: Text(
          item.title,
          style: done
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.onSurfaceVariant,
                )
              : null,
        ),
        subtitle: Text(lines.join('\n'), maxLines: 3, overflow: TextOverflow.ellipsis),
        trailing: Icon(categoryIcon(item.category), color: theme.colorScheme.primary),
      ),
    );
  }
}

/// Lembar isian untuk menambah atau mengubah rencana bucket list.
Future<void> showBucketForm(
  BuildContext context,
  AppData data, {
  BucketItem? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _BucketForm(data: data, existing: existing),
  );
}

class _BucketForm extends StatefulWidget {
  const _BucketForm({required this.data, this.existing});

  final AppData data;
  final BucketItem? existing;

  @override
  State<_BucketForm> createState() => _BucketFormState();
}

class _BucketFormState extends State<_BucketForm> {
  late final TextEditingController _title =
      TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _notes =
      TextEditingController(text: widget.existing?.notes ?? '');
  late final TextEditingController _memory =
      TextEditingController(text: widget.existing?.memoryNote ?? '');
  late String _category = widget.existing?.category ?? 'tempat';
  late bool _done = widget.existing?.done ?? false;
  late DateTime _completedAt = widget.existing?.completedAt ?? dateOnly(DateTime.now());
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _memory.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _completedAt.isAfter(today) ? today : _completedAt,
      firstDate: DateTime(2000),
      lastDate: today,
      helpText: 'Tanggal terlaksana',
    );
    if (picked != null) setState(() => _completedAt = picked);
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
      await widget.data.saveItem(BucketItem(
        id: widget.existing?.id,
        title: title,
        category: _category,
        notes: _notes.text,
        done: _done,
        completedAt: _done ? _completedAt : null,
        memoryNote: _memory.text,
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
        title: const Text('Hapus rencana ini?'),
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
      await widget.data.deleteItem(widget.existing!.id!);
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
    final editing = widget.existing?.id != null;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            editing ? 'Ubah rencana' : 'Rencana baru',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Apa yang ingin dilakukan?'),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final e in bucketCategoryLabels.entries)
                ChoiceChip(
                  avatar: Icon(categoryIcon(e.key), size: 18),
                  label: Text(e.value),
                  selected: _category == e.key,
                  onSelected: _busy ? null : (_) => setState(() => _category = e.key),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sudah terlaksana'),
            value: _done,
            onChanged: _busy ? null : (v) => setState(() => _done = v),
          ),
          if (_done) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tanggal terlaksana'),
              subtitle: Text(formatDate(_completedAt)),
              trailing: const Icon(Icons.calendar_month_outlined),
              onTap: _busy ? null : _pickDate,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _memory,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Catatan kenangan (opsional)'),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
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
