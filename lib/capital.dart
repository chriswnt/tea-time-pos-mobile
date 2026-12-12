import 'ui/tea_design.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'finance.dart';
import 'records.dart';

Future<Map<String, String>> choicesFrom(BusinessApi api, String path) async {
  final options = <String, String>{};
  for (int page = 1; ; page++) {
    final rows = await api.request(
      'GET',
      path,
      query: {'page': '$page', 'limit': '100'},
    );
    if (rows is! List) throw const FormatException();
    final before = options.length;
    for (final row in rows.whereType<Json>()) {
      if (row['id'] is String && row['name'] is String) {
        options[row['id']] = row['name'];
      }
    }
    if (path == 'cash/accounts' || rows.length < 100) return options;
    if (options.length == before) throw const FormatException();
  }
}

class Contribution extends StatelessWidget implements TeaRoutePage {
  const Contribution(this.api, {super.key});
  final BusinessApi api;
  @override
  Widget build(BuildContext context) => TeaScaffold(
    title: 'Setoran modal',
    body: DataView(
      load: () => Future.wait([
        choicesFrom(api, 'members'),
        choicesFrom(api, 'cash/accounts'),
      ]),
      builder: (data, reload) {
        final choices = data as List<Map<String, String>>;
        if (choices.any((v) => v.isEmpty)) {
          return const Center(
            child: Text('Siapkan anggota dan akun penerimaan terlebih dahulu.'),
          );
        }
        return RecordEditor(
          api,
          'capital',
          [
            InputSpec('member_id', 'Anggota', options: choices[0]),
            const ExpenseAmount(),
            const BusinessDate(),
            InputSpec('account_id', 'Akun penerimaan', options: choices[1]),
            const InputSpec('notes', 'Catatan', optional: true),
          ],
          null,
          embedded: true,
          confirmation:
              'Konfirmasi penerimaan setoran modal ke akun yang dipilih?',
        );
      },
    ),
  );
}
