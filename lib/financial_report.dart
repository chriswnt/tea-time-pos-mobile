import 'package:flutter/material.dart';
import 'api.dart';
import 'data_view.dart';
import 'ui/period_picker.dart';
import 'ui/tea_design.dart';

class FinancialReport extends StatefulWidget {
  const FinancialReport(this.api, this.path, this.metrics, {super.key});
  final BusinessApi api;
  final String path;
  final Map<String, String> metrics;
  @override
  State<FinancialReport> createState() => _FinancialReportState();
}

class _FinancialReportState extends State<FinancialReport> {
  late DateTimeRange period;
  int version = 0;
  @override
  void initState() {
    super.initState();
    period = periodeBulanIni();
  }

  String date(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<void> choosePeriod() async {
    final next = await pilihPeriode(context, period);
    if (next != null && mounted) setState(() => period = next);
  }

  @override
  Widget build(BuildContext context) {
    final from = date(period.start), to = date(period.end);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              TeaPeriodButton(
                label: labelPeriode(period),
                onTap: choosePeriod,
              ),
              const Spacer(),
              Text(
                '$from — $to',
                style: const TextStyle(fontSize: 10.5, color: Tea.muted),
              ),
            ],
          ),
        ),
        Expanded(
          child: DataView(
            api: widget.api,
            key: ValueKey((from, to, version)),
            load: () => widget.api.request(
              'GET',
              widget.path,
              query: {'from': from, 'to': to},
            ),
            builder: (data, reload) {
              final summary = data is Json ? data['summary'] ?? data : null;
              if (summary is! Json) {
                return const TeaEmpty(
                  message: 'Ringkasan belum tersedia.',
                );
              }
              return RefreshIndicator(
                color: Tea.brown,
                onRefresh: () async => reload(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    TeaCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          for (final m in widget.metrics.entries)
                            ValueLine(
                              m.value,
                              rupiah(summary[m.key]),
                              strong:
                                  m.key == 'net_profit' ||
                                  m.key == 'closing_balance' ||
                                  m.key == 'closing_capital',
                            ),
                        ],
                      ),
                    ),
                    if (data is Json && data['coverage_note'] is String) ...[
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 14,
                            color: Tea.muted,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${data['coverage_note']}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Tea.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: reload,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Muat ulang'),
                    ),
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
