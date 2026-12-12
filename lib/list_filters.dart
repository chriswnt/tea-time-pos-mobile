import 'ui/tea_form.dart';
import 'ui/tea_design.dart';

import 'package:flutter/material.dart';

class ListFilters extends StatefulWidget {
  const ListFilters(this.resource, this.current, {super.key});
  final String resource;
  final Map<String, String> current;
  @override
  State<ListFilters> createState() => _ListFiltersState();
}

class _ListFiltersState extends State<ListFilters> {
  late final values = Map.of(widget.current);
  Widget choices(String key, String label, List<String> options) =>
      TeaFormField(
        label,
        DropdownButtonFormField<String>(
          initialValue: values[key] ?? '',
          items: [
            const DropdownMenuItem(value: '', child: Text('Semua')),
            for (final option in options)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: (v) {
            if (v == null || v.isEmpty) {
              values.remove(key);
            } else {
              values[key] = v;
            }
          },
        ),
      );
  @override
  Widget build(BuildContext context) {
    final sales = widget.resource == 'sales',
        products = widget.resource == 'products';
    return TeaScaffold(
      title: 'Filter',
      body: TeaFormBody(
        title: 'Kriteria filter',
        icon: Icons.filter_list,
        action: TeaFormAction(
          'Terapkan',
          () => Navigator.pop(context, values),
          icon: Icons.check,
        ),
        children: [
          if (widget.resource == 'purchases') ...[
            choices('receipt_status', 'Status penerimaan', [
              'DRAFT',
              'PENDING',
              'RECEIVED',
              'CANCELLED',
            ]),
            choices('payment_status', 'Status pembayaran', [
              'UNPAID',
              'PARTIAL',
              'PAID',
            ]),
          ],
          if (products ||
              sales ||
              widget.resource == 'expenses' ||
              widget.resource == 'production')
            choices(
              'status',
              'Status',
              products
                  ? ['active', 'inactive']
                  : sales
                  ? ['POSTED', 'VOID']
                  : widget.resource == 'production'
                  ? ['DRAFT', 'POSTED']
                  : ['DRAFT', 'POSTED', 'REVERSED'],
            ),
          if (sales)
            choices('payment_method', 'Pembayaran', [
              'CASH',
              'QRIS',
              'TRANSFER',
            ]),
          if (!products)
            TextButton.icon(
              icon: const Icon(Icons.date_range),
              label: Text(
                values['from'] == null
                    ? 'Pilih periode'
                    : "${values['from']} — ${values['to']}",
              ),
              onPressed: () async {
                final period = await showDateRangePicker(
                  context: context,
                  useRootNavigator: false,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  initialDateRange: values['from'] == null
                      ? null
                      : DateTimeRange(
                          start: DateTime.parse(values['from']!),
                          end: DateTime.parse(values['to']!),
                        ),
                );
                if (period != null && mounted) {
                  setState(() {
                    values['from'] = period.start
                        .toIso8601String()
                        .split('T')
                        .first;
                    values['to'] = period.end
                        .toIso8601String()
                        .split('T')
                        .first;
                  });
                }
              },
            ),
          TextButton(
            onPressed: () => Navigator.pop(context, <String, String>{}),
            child: const Text('Reset filter'),
          ),
        ],
      ),
    );
  }
}
