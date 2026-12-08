import 'config.dart';
import 'package:flutter/material.dart';

void main() => runApp(const TeaTimeApp());

class TeaTimeApp extends StatelessWidget {
  const TeaTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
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
    return MaterialApp(
      title: 'Tea Time POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colors,
        scaffoldBackgroundColor: const Color(0xfffaf7f0),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const BootstrapScreen(),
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
                  AppConfig.read() == null ? 'Layanan belum dikonfigurasi' : 'Konfigurasi layanan siap',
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

