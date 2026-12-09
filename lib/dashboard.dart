import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'inventory.dart';
import 'reports.dart';
import 'sales.dart';
import 'staff.dart';
import 'ui/period_picker.dart';
import 'ui/tea_design.dart';

class QuickLink {
  const QuickLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class Dashboard extends StatefulWidget {
  const Dashboard({
    super.key,
    required this.api,
    required this.staff,
    required this.onOpenCashier,
    required this.quickLinks,
  });
  final BusinessApi api;
  final Staff staff;
  final VoidCallback? onOpenCashier;
  final List<QuickLink> quickLinks;
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  DateTimeRange period = periodeBulanIni();
  int version = 0;

  Future<void> choosePeriod() async {
    final next = await pilihPeriode(context, period);
    if (next != null && mounted) setState(() => period = next);
  }

  Future<Json> load() async {
    try {
      final data = await widget.api.request(
        'GET',
        'dashboard',
        query: {
          'from': tanggalApi(period.start),
          'to': tanggalApi(period.end),
        },
      );
      if (data is Json) return data;
    } on Exception {
      return {};
    }
    return {};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Wordmark(
          size: 25,
          subtitle: 'Point of Sale',
          start: true,
          light: true,
        ),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    NotificationsPage(api: widget.api, staff: widget.staff),
              ),
            ),
            icon: const Icon(Icons.notifications_none, size: 22),
          ),
          IconButton(
            tooltip: 'Analitik penjualan',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SalesReportPage(
                  widget.api,
                  initialPeriod: period,
                ),
              ),
            ),
            icon: const Icon(Icons.insights_outlined, size: 21),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: DataView(
          api: widget.api,
          key: ValueKey((tanggalApi(period.start), tanggalApi(period.end), version)),
          load: load,
          builder: (data, refresh) {
            final root = data is Json ? data : <String, dynamic>{};
            final summary = root['summary'] is Json
                ? root['summary'] as Json
                : root;
            return RefreshIndicator(
              color: Tea.brown,
              onRefresh: () async => refresh(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, ${widget.staff.name}!',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Tea.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              tanggal(hariIni()),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Tea.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      TeaPeriodButton(
                        label: labelPeriode(period),
                        onTap: choosePeriod,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _RevenueCard(summary: summary),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.trending_up,
                          label: 'Laba kotor',
                          value: summary['gross_profit'],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.receipt_long_outlined,
                          label: 'Pengeluaran',
                          value:
                              summary['operating_expenses'] ??
                              summary['expenses'] ??
                              summary['expense_total'],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (widget.onOpenCashier != null)
                    FilledButton(
                      onPressed: widget.onOpenCashier,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 50),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Text(
                                'Buat transaksi baru',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_forward, size: 19),
                        ],
                      ),
                    ),
                  const SectionHeader('Akses cepat'),
                  if (widget.quickLinks.isEmpty)
                    const Text(
                      'Akses cepat belum tersedia untuk akun ini.',
                      style: TextStyle(fontSize: 12, color: Tea.muted),
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (index, link) in widget.quickLinks.indexed) ...[
                          if (index > 0) const SizedBox(width: 8),
                          Expanded(
                            child: QuickAction(
                              icon: link.icon,
                              label: link.label,
                              onTap: link.onTap,
                            ),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RevenueCard extends StatelessWidget {
  const _RevenueCard({required this.summary});
  final Json summary;
  @override
  Widget build(BuildContext context) {
    final value = summary['net_sales'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: Tea.brown,
        borderRadius: Tea.radiusLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.payments_outlined, size: 15, color: Colors.white70),
              SizedBox(width: 6),
              Text(
                'Pendapatan',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value is num ? rupiah(value) : '—',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const Divider(color: Colors.white24, height: 28),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: 'Total transaksi',
                  value: '${summary['transaction_count'] ?? '—'}',
                ),
              ),
              Container(width: 1, height: 32, color: Colors.white24),
              const SizedBox(width: 16),
              Expanded(
                child: _HeroMetric(
                  label: 'Total botol',
                  value: '${summary['quantity_sold'] ?? '—'}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 10.5, color: Colors.white70),
      ),
      const SizedBox(height: 3),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final dynamic value;
  @override
  Widget build(BuildContext context) => TeaCard(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TeaIcon(icon, size: 30),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                style: const TextStyle(fontSize: 10.5, color: Tea.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value is num ? rupiah(value) : '—',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _Notice {
  const _Notice({
    required this.kind,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.tone,
    this.sale,
    this.stock,
  });
  final String kind;
  final IconData icon;
  final String title;
  final String subtitle;
  final String meta;
  final TeaTone tone;
  final Json? sale;
  final Json? stock;
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.api, required this.staff});
  final BusinessApi api;
  final Staff staff;
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String filter = 'Semua';
  int version = 0;

  Future<List<_Notice>> load() async {
    final notices = <_Notice>[];
    if (widget.staff.can('sales.read')) {
      try {
        final rows = await widget.api.request(
          'GET',
          'sales',
          query: {'limit': '6', 'page': '1'},
        );
        if (rows is List) {
          for (final row in rows.whereType<Json>()) {
            if (row['id'] is! String) continue;
            final status = '${row['status'] ?? ''}';
            final rawDate = '${row['business_date'] ?? ''}';
            final parsed = DateTime.tryParse(rawDate);
            final dateLabel = parsed == null ? rawDate : periodeRingkas(parsed);
            notices.add(
              _Notice(
                kind: 'Transaksi',
                icon: Icons.receipt_long_outlined,
                title: 'Transaksi ${row['invoice'] ?? row['id']}',
                subtitle:
                    '${rupiah(row['net_total'])} · ${status.isEmpty ? 'Status belum tersedia' : status}',
                meta:
                    '$dateLabel${row['time'] == null ? '' : ' · ${row['time']}'}',
                tone: status == 'POSTED'
                    ? TeaTone.success
                    : status == 'VOID'
                    ? TeaTone.danger
                    : TeaTone.warning,
                sale: row,
              ),
            );
          }
        }
      } on Exception {
        // The notification feed is best-effort; the page still renders.
      }
    }
    if (widget.staff.features.contains('inventory') &&
        widget.staff.can('inventory.read')) {
      try {
        final rows = await widget.api.request(
          'GET',
          'inventory',
          query: {'limit': '100', 'page': '1'},
        );
        if (rows is List) {
          for (final row in rows.whereType<Json>()) {
            final balance = row['balance'];
            if (balance is num && balance <= 5) {
              notices.insert(
                0,
                _Notice(
                  kind: 'Stok',
                  icon: Icons.inventory_2_outlined,
                  title: 'Stok ${row['name'] ?? 'barang'} menipis',
                  subtitle:
                      'Sisa ${balance.toString()} ${row['unit'] ?? ''} · ${row['tracking_status'] ?? 'Pantau stok'}',
                  meta: 'Perlu tindak lanjut',
                  tone: balance <= 0 ? TeaTone.danger : TeaTone.warning,
                  stock: row,
                ),
              );
            }
          }
        }
      } on Exception {
        // Stock alerts depend on optional inventory access.
      }
    }
    if (notices.isEmpty) {
      notices.add(
        const _Notice(
          kind: 'Sistem',
          icon: Icons.check_circle_outline,
          title: 'Semua operasional normal',
          subtitle: 'Belum ada transaksi atau peringatan stok baru.',
          meta: 'Hari ini',
          tone: TeaTone.success,
        ),
      );
    }
    return notices;
  }

  void openNotice(_Notice notice) {
    final sale = notice.sale;
    final stock = notice.stock;
    if (sale != null && sale['id'] is String) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SaleDetail(
            widget.api,
            sale['id'].toString(),
            allowVoid:
                widget.staff.role == 'owner' && widget.staff.can('sales.void'),
          ),
        ),
      );
      return;
    }
    if (stock != null &&
        widget.staff.role == 'owner' &&
        widget.staff.data['inventory_adjustment_mode'] == 'physical_count' &&
        widget.staff.can('inventory.adjust')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => StockCount(widget.api, stock)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = const ['Semua', 'Transaksi', 'Stok', 'Sistem'];
    return TeaScaffold(
      title: 'Notifikasi',
      actions: [
        IconButton(
          tooltip: 'Muat ulang',
          onPressed: () => setState(() => version++),
          icon: const Icon(Icons.refresh, size: 20),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                for (final item in filters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item),
                      selected: filter == item,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => filter = item),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: DataView(
              api: widget.api,
              key: ValueKey(version),
              load: load,
              builder: (data, refresh) {
                final rows = (data is List ? data : const [])
                    .whereType<_Notice>()
                    .where((n) => filter == 'Semua' || n.kind == filter)
                    .toList();
                if (rows.isEmpty) {
                  return TeaEmpty(
                    icon: Icons.notifications_none,
                    message: 'Tidak ada notifikasi $filter.',
                    action: OutlinedButton(
                      onPressed: refresh,
                      child: const Text('Muat ulang'),
                    ),
                  );
                }
                return RefreshIndicator(
                  color: Tea.brown,
                  onRefresh: () async => refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final notice = rows[index];
                      return TeaCard(
                        onTap: notice.sale != null || notice.stock != null
                            ? () => openNotice(notice)
                            : null,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TeaIcon(notice.icon, size: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          notice.title,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      TeaPill(notice.kind, tone: notice.tone),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    notice.subtitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Tea.brownSoft,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    notice.meta,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: Tea.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
