import 'report_sections.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'ui/tea_design.dart';

String groupRupiahDigits(String digits) =>
    digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

String rupiah(dynamic value) {
  if (value is! num) return 'Belum dikonfigurasi';
  final digits = groupRupiahDigits(value.abs().round().toString());
  return '${value < 0 ? '−' : ''}Rp$digits';
}

const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];
const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

String tanggal(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

String tanggalPendek(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

String tanggalApi(DateTime d) => d.toIso8601String().substring(0, 10);

DateTime hariIni() {
  final t = DateTime.now().toUtc().add(const Duration(hours: 7));
  return DateTime(t.year, t.month, t.day);
}

DateTimeRange periodeBulanIni([DateTime? now]) {
  final n = now ?? hariIni();
  return DateTimeRange(start: DateTime(n.year, n.month), end: n);
}

String labelPeriode(DateTimeRange period) {
  final now = hariIni();
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  if (period.start == now && period.end == now) return 'Hari ini';
  if (period.start == yesterday && period.end == yesterday) return 'Kemarin';
  if (period.start == DateTime(now.year, now.month) && period.end == now) {
    return 'Bulan ini';
  }
  return '${periodeRingkas(period.start)} – ${periodeRingkas(period.end)}';
}

String periodeRingkas(DateTime d) =>
    '${d.day} ${_bulan[d.month - 1].substring(0, 3)} ${d.year}';

class DataView extends StatefulWidget {
  const DataView({
    super.key,
    required this.load,
    required this.builder,
    this.api,
    this.placeholderBuilder,
  });
  final BusinessApi? api;
  final Widget Function(Widget)? placeholderBuilder;
  final Future<dynamic> Function() load;
  final Widget Function(dynamic, VoidCallback) builder;
  @override
  State<DataView> createState() => _DataViewState();
}

class _DataViewState extends State<DataView> {
  late Future<dynamic> result = widget.load();
  @override
  void initState() {
    super.initState();
    widget.api?.changes.addListener(reload);
  }

  @override
  void didUpdateWidget(DataView old) {
    super.didUpdateWidget(old);
    old.api?.changes.removeListener(reload);
    widget.api?.changes.addListener(reload);
  }

  @override
  void dispose() {
    widget.api?.changes.removeListener(reload);
    super.dispose();
  }

  void reload() => setState(() {
    result = widget.load();
  });
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: result,
    builder: (context, s) {
      if (s.connectionState != ConnectionState.done) {
        const loading = TeaLoading();
        return widget.placeholderBuilder?.call(loading) ?? loading;
      }
      if (s.hasError) {
        final e = s.error;
        final error = TeaErrorView(
          message: e is ApiError ? e.message : 'Tidak dapat memuat data.',
          onRetry: reload,
        );
        return widget.placeholderBuilder?.call(error) ?? error;
      }
      return widget.builder(s.data, reload);
    },
  );
}

class Overview extends StatefulWidget {
  const Overview(this.api, this.path, {super.key});
  final BusinessApi api;
  final String path;
  @override
  State<Overview> createState() => _OverviewState();
}

class _OverviewState extends State<Overview> {
  static DateTime get today {
    final t = DateTime.now().toUtc().add(const Duration(hours: 7));
    return DateTime(t.year, t.month, t.day);
  }

  DateTimeRange period = DateTimeRange(start: today, end: today);
  String date(DateTime d) => d.toIso8601String().substring(0, 10);
  @override
  Widget build(BuildContext context) {
    final from = date(period.start), to = date(period.end);
    return Column(
      children: [
        Wrap(
          spacing: 4,
          children: [
            for (final preset in ['Hari ini', 'Kemarin', 'Bulan ini'])
              TextButton(
                onPressed: () {
                  final now = today,
                      yesterday = DateTime(now.year, now.month, now.day - 1);
                  setState(
                    () => period = switch (preset) {
                      'Kemarin' => DateTimeRange(
                        start: yesterday,
                        end: yesterday,
                      ),
                      'Bulan ini' => DateTimeRange(
                        start: DateTime(now.year, now.month),
                        end: now,
                      ),
                      _ => DateTimeRange(start: now, end: now),
                    },
                  );
                },
                child: Text(preset),
              ),
          ],
        ),
        TextButton.icon(
          icon: const Icon(Icons.date_range),
          label: Text('$from — $to'),
          onPressed: () async {
            final range = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2000),
              lastDate: today,
              initialDateRange: period,
            );
            if (mounted && range != null) setState(() => period = range);
          },
        ),
        Expanded(
          child: DataView(
            api: widget.api,
            key: ValueKey((from, to)),
            load: () => widget.api.request(
              'GET',
              widget.path,
              query: {'from': from, 'to': to},
            ),
            builder: (data, refresh) {
              final summary = data is Json ? data['summary'] ?? data : null;
              if (summary is! Json) {
                return const Center(child: Text('Ringkasan tidak tersedia.'));
              }
              return RefreshIndicator(
                color: Tea.brown,
                onRefresh: () async => refresh(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Ringkasan penjualan',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    ListTile(
                      title: const Text('Penjualan bersih'),
                      subtitle: Text(rupiah(summary['net_sales'])),
                    ),
                    ListTile(
                      title: const Text('Jumlah transaksi'),
                      subtitle: Text(
                        '${summary['transaction_count'] ?? 'Belum tersedia'}',
                      ),
                    ),
                    ListTile(
                      title: const Text('Botol terjual'),
                      subtitle: Text(
                        '${summary['quantity_sold'] ?? 'Belum tersedia'}',
                      ),
                    ),
                    if (summary['transaction_count'] == 0)
                      const Text('Belum ada transaksi pada periode ini.'),
                    if (summary['gross_profit'] != null)
                      ListTile(
                        title: const Text('Laba kotor'),
                        subtitle: Text(rupiah(summary['gross_profit'])),
                      ),
                    if (summary['discount_total'] != null)
                      ListTile(
                        title: const Text('Diskon'),
                        subtitle: Text(rupiah(summary['discount_total'])),
                      ),
                    if (data is Json) ReportSections(data),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
