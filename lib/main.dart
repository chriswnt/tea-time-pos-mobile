import 'ui/tea_design.dart';
export 'ui/tea_design.dart' show teaTheme;
import 'development.dart';
import 'ui/splash.dart';

import 'config.dart';
import 'session.dart';
import 'session_store.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TeaTimeApp(bootstrap: true));
}

class TeaTimeApp extends StatelessWidget {
  const TeaTimeApp({super.key, this.config, this.bootstrap = false});
  final bool bootstrap;
  final AppConfig? config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tea Time POS',
      debugShowCheckedModeBanner: false,
      theme: teaTheme(),
      home: bootstrap
          ? const _Startup()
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
                Text(
                  AppConfig.read() == null
                      ? 'Layanan belum dikonfigurasi'
                      : 'Konfigurasi layanan siap',
                  textAlign: TextAlign.center,
                ),
                const Text(
                  'Hubungi pengelola untuk menyiapkan koneksi aplikasi.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Startup extends StatefulWidget {
  const _Startup();
  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  late Future<AppConfig?> ready = initialize();
  final developmentPreview = AppConfig.useMock();
  bool demoSession = false;
  Future<AppConfig?> initialize() async {
    await WidgetsBinding.instance.endOfFrame;
    final config = AppConfig.read();
    if (config != null && !developmentPreview) {
      await Supabase.initialize(
        url: config.auth.toString(),
        publishableKey: config.publicKey,
        authOptions: FlutterAuthClientOptions(
          localStorage: SessionStore(config.auth.host),
        ),
      );
    }
    return config;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<AppConfig?>(
    future: ready,
    builder: (context, s) {
      if (s.connectionState != ConnectionState.done) return const TeaSplash();
      if (s.hasError) {
        return Scaffold(
          body: Center(
            child: OutlinedButton(
              onPressed: () => setState(() {
                ready = initialize();
              }),
              child: const Text('Koneksi gagal · Coba lagi'),
            ),
          ),
        );
      }
      if (developmentPreview) {
        return demoSession
            ? DevelopmentHome(
                onLogout: () => setState(() => demoSession = false),
              )
            : LoginScreen(onDemo: () => setState(() => demoSession = true));
      }
      return s.data == null ? const BootstrapScreen() : SessionGate(s.data!);
    },
  );
}
