import 'package:flutter/material.dart';

import '../data_view.dart';
import 'tea_design.dart';

Future<DateTimeRange?> pilihPeriode(
  BuildContext context,
  DateTimeRange current,
) async {
  final now = hariIni();
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  bool isSame(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  final pilihan = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Pilih periode',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.today_outlined),
            title: const Text('Hari ini'),
            trailing: isSame(current.start, now) && isSame(current.end, now)
                ? const Icon(Icons.check, color: Tea.brown)
                : null,
            onTap: () => Navigator.pop(ctx, 'today'),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Kemarin'),
            trailing:
                isSame(current.start, yesterday) && isSame(current.end, yesterday)
                ? const Icon(Icons.check, color: Tea.brown)
                : null,
            onTap: () => Navigator.pop(ctx, 'yesterday'),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_view_month_outlined),
            title: const Text('Bulan ini'),
            trailing:
                isSame(current.start, DateTime(now.year, now.month)) &&
                    isSame(current.end, now)
                ? const Icon(Icons.check, color: Tea.brown)
                : null,
            onTap: () => Navigator.pop(ctx, 'month'),
          ),
          ListTile(
            leading: const Icon(Icons.date_range),
            title: const Text('Pilih tanggal'),
            onTap: () => Navigator.pop(ctx, 'custom'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (pilihan == null) return null;
  if (!context.mounted) return null;
  return switch (pilihan) {
    'today' => DateTimeRange(start: now, end: now),
    'yesterday' => DateTimeRange(start: yesterday, end: yesterday),
    'month' => periodeBulanIni(now),
    _ => await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: current,
    ),
  };
}
