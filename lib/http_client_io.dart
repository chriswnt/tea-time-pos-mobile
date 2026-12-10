import 'dart:io';

import 'package:http/io_client.dart';

IOClient createClient() =>
    IOClient(HttpClient()..connectionTimeout = const Duration(seconds: 10));
