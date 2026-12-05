import 'package:flutter/material.dart';

import '../app_data.dart';
import '../date_utils.dart';
import '../models.dart';
import '../widgets/error_view.dart';

/// Beranda: hitung hari bersama dan tanggal penting terdekat.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.data});

  final AppData data;

  static const _maxUpcoming = 3;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final hasData = data.startDate != null || data.dates.isNotEmpty;
        if (data.loading && !hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (data.error != null && !hasData) {
          return ErrorView(message: data.error!, onRetry: data.load);
        }

        final today = dateOnly(DateTime.now());
        final next = data
            .upcoming(today)
            .where((u) => u.daysLeft >= 0)
            .take(_maxUpcoming)
            .toList();

        return RefreshIndicator(
          onRefresh: data.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _DaysCard(
                startDate: data.startDate,
                today: today,
                onPickDate: () => _pickStartDate(context),
              ),
              const SizedBox(height: 24),
              Text('Berikutnya', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (next.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Belum ada tanggal penting. Tambahkan di tab Tanggal.'),
                  ),
                )
              else
                for (final u in next) _UpcomingTile(upcoming: u),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: data.startDate ?? DateTime(2025, 1, 10),
      firstDate: DateTime(2000),
      lastDate: dateOnly(DateTime.now()),
      helpText: 'Tanggal jadian',
    );
    if (picked == null) return;
    try {
      await data.saveStartDate(picked);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan tanggal jadian.')),
        );
      }
    }
  }
}

class _DaysCard extends StatelessWidget {
  const _DaysCard({
    required this.startDate,
    required this.today,
    required this.onPickDate,
  });

  final DateTime? startDate;
  final DateTime today;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = startDate;

    if (start == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text('Tanggal jadian belum diatur.'),
              const SizedBox(height: 12),
              FilledButton(onPressed: onPickDate, child: const Text('Atur tanggal jadian')),
            ],
          ),
        ),
      );
    }

    final days = daysBetween(start, today);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 8, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Sudah bersama selama', style: theme.textTheme.titleMedium),
                ),
                IconButton(
                  tooltip: 'Ubah tanggal jadian',
                  icon: const Icon(Icons.edit_calendar_outlined),
                  onPressed: onPickDate,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$days',
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text('hari', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text(describeElapsed(elapsed(start, today)), style: theme.textTheme.bodyLarge),
                  Text('sejak ${formatDate(start)}', style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingTile extends StatelessWidget {
  const _UpcomingTile({required this.upcoming});

  final UpcomingDate upcoming;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final u = upcoming;
    final subtitle = u.ordinal == null
        ? formatDate(u.occurrence)
        : '${formatDate(u.occurrence)} · ke-${u.ordinal}';
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(Icons.event, color: theme.colorScheme.primary),
        title: Text(u.item.title),
        subtitle: Text(subtitle),
        trailing: Text(
          countdownLabel(u.daysLeft),
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
