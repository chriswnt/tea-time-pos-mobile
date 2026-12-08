import 'workspace.dart';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'api.dart';
import 'config.dart';

class SessionGate extends StatelessWidget {
  const SessionGate(this.config, {super.key});
  final AppConfig config;
  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, _) {
        final session = auth.currentSession;
        if (session == null) return const LoginScreen();
        return ProfileGate(
          key: ValueKey(session.user.id),
          api: BusinessApi(
            config,
            () => auth.currentSession?.user.id == session.user.id
                ? auth.currentSession?.accessToken
                : null,
            refreshSession: () async {
              await auth.refreshSession();
            },
          ),
        );
      },
    );
  }
}

class ProfileGate extends StatefulWidget {
  const ProfileGate({super.key, required this.api});
  final BusinessApi api;
  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  void recheck() {
    if (mounted) {
      setState(() {
        profile = widget.api.request('GET', 'me');
      });
    }
  }

  @override
  void initState() {
    super.initState();
    widget.api.accessDenied.addListener(recheck);
  }

  @override
  void didUpdateWidget(ProfileGate old) {
    super.didUpdateWidget(old);
    old.api.accessDenied.removeListener(recheck);
    widget.api.accessDenied.addListener(recheck);
  }

  @override
  void dispose() {
    widget.api.accessDenied.removeListener(recheck);
    super.dispose();
  }

  late Future<dynamic> profile = widget.api.request('GET', 'me');
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: profile,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final data = snapshot.data;
      if (data is! Json) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Profil belum dapat diverifikasi.'),
                TextButton(
                  onPressed: () => recheck(),
                  child: const Text('Coba lagi'),
                ),
                const LogoutButton(),
              ],
            ),
          ),
        );
      }
      return Navigator(
        key: ObjectKey(data),
        onGenerateRoute: (_) => MaterialPageRoute(
          builder: (_) =>
              Workspace(widget.api, Staff(data), const LogoutButton()),
        ),
      );
    },
  );
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () async {
      try {
        await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
      } on Exception {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal keluar. Silakan coba lagi.')),
          );
        }
      }
    },
    child: const Text('Keluar'),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool visible = false;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email.text.trim(),
        password: password.text,
      );
    } on Exception {
      if (mounted) {
        setState(
          () => error = 'Gagal masuk. Periksa kredensial dan koneksi Anda.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AutofillGroup(
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Tea Time.',
                      style: TextStyle(fontFamily: 'serif', fontSize: 40),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Selamat datang kembali',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.username],
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (v) =>
                          RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                              .hasMatch(v?.trim() ?? '')
                          ? null
                          : 'Masukkan email yang valid.',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: password,
                      obscureText: !visible,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => submit(),
                      decoration: InputDecoration(
                        labelText: 'Kata sandi',
                        suffixIcon: IconButton(
                          tooltip: visible
                              ? 'Sembunyikan kata sandi'
                              : 'Tampilkan kata sandi',
                          icon: Icon(
                            visible ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () => setState(() => visible = !visible),
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Isi kata sandi.' : null,
                    ),
                    if (error != null) Text(error!),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: Text(busy ? 'Memproses…' : 'Masuk'),
                    ),
                    const Text(
                      'Aplikasi internal Tea Time',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
