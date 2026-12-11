import 'dart:async';
import 'dart:convert';

import 'ui/tea_design.dart';
export 'ui/tea_design.dart' show teaTheme;
import 'ui/splash.dart';

import 'config.dart';
import 'http_client.dart';
import 'session.dart';
import 'session_store.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TeaTimeApp(bootstrap: true));
}

class TeaTimeApp extends StatelessWidget {
  const TeaTimeApp({
    super.key,
    this.config,
    this.bootstrap = false,
    this.liveDefaults = true,
  });
  final bool bootstrap;
  final bool liveDefaults;
  final AppConfig? config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tea Time POS',
      debugShowCheckedModeBanner: false,
      theme: teaTheme(),
      home: bootstrap
          ? _Startup(liveDefaults: liveDefaults)
          : config == null
          ? const BootstrapScreen()
          : SessionGate(config!),
    );
  }
}

class BootstrapScreen extends StatelessWidget {
  const BootstrapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Tea Time.',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 40,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const Text('Point of Sale'),
                  const SizedBox(height: 32),
                  const Text(
                    'Konfigurasi layanan belum lengkap',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'API_BASE_URL, SUPABASE_URL, dan SUPABASE_ANON_KEY tidak valid. '
                    'Nilai default tersedia untuk flutter run; gunakan '
                    '--dart-define atau --dart-define-from-file untuk menimpa.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfigurationError implements Exception {
  const _ConfigurationError();
}

class _ConnectionError implements Exception {
  const _ConnectionError();
}

bool _supabaseReady = false;

Future<void> _checkBackend(AppConfig config) async {
  final client = createClient();
  try {
    final response = await client
        .get(
          config.resource('health'),
          headers: const {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw const _ConnectionError();
    final body = jsonDecode(response.body);
    final data = body is Map ? body['data'] : null;
    if (data is! Map || data['status'] != 'ok' || data['database'] != 'ok') {
      throw const _ConnectionError();
    }
  } on _ConnectionError {
    rethrow;
  } on Exception {
    throw const _ConnectionError();
  } finally {
    client.close();
  }
}

class _Startup extends StatefulWidget {
  const _Startup({required this.liveDefaults});
  final bool liveDefaults;
  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  late Future<AppConfig> ready = initialize();

  Future<AppConfig> initialize() async {
    await WidgetsBinding.instance.endOfFrame;
    final config = widget.liveDefaults ? AppConfig.live() : AppConfig.read();
    if (config == null) throw const _ConfigurationError();
    if (!_supabaseReady) {
      await Supabase.initialize(
        url: config.auth.toString(),
        publishableKey: config.publicKey,
        authOptions: FlutterAuthClientOptions(
          localStorage: SessionStore(config.auth.host),
        ),
      );
      _supabaseReady = true;
    }
    await _checkBackend(config);
    return config;
  }

  void retry() {
    setState(() {
      ready = initialize();
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<AppConfig>(
    future: ready,
    builder: (context, s) {
      if (s.connectionState != ConnectionState.done) return const TeaSplash();
      if (s.error is _ConfigurationError) return const BootstrapScreen();
      if (s.hasError) {
        return Scaffold(
          body: SafeArea(
            child: TeaErrorView(
              message:
                  'Tidak dapat terhubung ke layanan Tea Time. '
                  'Pastikan backend berjalan dan dapat dijangkau.',
              onRetry: retry,
            ),
          ),
        );
      }
      return SessionGate(s.data!);
    },
  );
}
