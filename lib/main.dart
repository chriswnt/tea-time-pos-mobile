import 'development.dart';
import 'package:flutter/foundation.dart';
import 'config.dart';
import 'session.dart';
import 'session_store.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
  runApp(TeaTimeApp(config: config));
}

class TeaTimeApp extends StatelessWidget {
  const TeaTimeApp({super.key, this.config});
  final AppConfig? config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tea Time POS',
      debugShowCheckedModeBanner: false,
      theme: teaTheme(),
      home: developmentPreview ? const DevelopmentHome() : config == null ? const BootstrapScreen() : SessionGate(config!),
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

const developmentPreview = kDebugMode && bool.fromEnvironment('DEV_MOCK');

ThemeData teaTheme(){
    const colors = ColorScheme.light(
      primary: Color(0xff503729),
      secondary: Color(0xffede1c8),
      onSecondary: Color(0xff503729),
      tertiary: Color(0xffe7cb16),
      onTertiary: Color(0xff503729),
      surface: Colors.white,
      onSurface: Color(0xff26231f),
      outlineVariant: Color(0xffe5dfd5),
      error: Color(0xffc14444),
    );
    return ThemeData(
        useMaterial3: true,
        colorScheme: colors,
        scaffoldBackgroundColor: const Color(0xfffaf7f0),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      );
}

