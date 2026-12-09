import 'ui/tea_design.dart';
import 'workspace.dart';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'api.dart';
import 'config.dart';
import 'backend_api.dart';

class SessionGate extends StatefulWidget {
  const SessionGate(this.config, {super.key});
  final AppConfig config;
  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  String? userId;
  TeaTimeApi? api;
  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, _) {
        final session = auth.currentSession;
        if (session == null) {
          api = null;
          userId = null;
          return const LoginScreen();
        }
        if (api == null || userId != session.user.id) {
          userId = session.user.id;
          api = TeaTimeApi(
            widget.config,
            () => auth.currentSession?.user.id == session.user.id
                ? auth.currentSession?.accessToken
                : null,
            refreshSession: () async {
              await auth.refreshSession();
            },
          );
        }
        return ProfileGate(key: ValueKey(userId), api: api!);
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
  bool loadingProfile = false;
  Future<dynamic> loadProfile() async {
    loadingProfile = true;
    try {
      return await widget.api.request('GET', 'me');
    } finally {
      loadingProfile = false;
    }
  }

  void recheck() {
    if (loadingProfile) return;
    if (mounted) {
      setState(() {
        profile = loadProfile();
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

  late Future<dynamic> profile = loadProfile();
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
  const LoginScreen({super.key, this.onDemo});
  final VoidCallback? onDemo;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _rememberKey = 'login.email';
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  final store = const FlutterSecureStorage();
  bool visible = false;
  bool busy = false;
  bool remember = false;
  String? error;

  @override
  void initState() {
    super.initState();
    if (widget.onDemo != null) {
      email.text = 'owner@demo.invalid';
      password.text = 'teatime-demo';
      remember = true;
    }
    restoreRemembered();
  }

  Future<void> restoreRemembered() async {
    try {
      final saved = await store.read(key: _rememberKey);
      if (!mounted || saved == null || email.text.isNotEmpty) return;
      setState(() {
        email.text = saved;
        remember = true;
      });
    } on Exception {
      return;
    }
  }

  Future<void> saveRemembered() async {
    try {
      if (remember) {
        await store.write(key: _rememberKey, value: email.text.trim());
      } else {
        await store.delete(key: _rememberKey);
      }
    } on Exception {
      return;
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    if (widget.onDemo != null) {
      await saveRemembered();
      widget.onDemo!();
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email.text.trim(),
        password: password.text,
      );
      await saveRemembered();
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

  Widget label(String text) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Tea.brownSoft,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - 48,
              maxWidth: 420,
            ),
            child: Center(
              child: AutofillGroup(
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Wordmark(size: 44),
                      const SizedBox(height: 34),
                      const Text(
                        'Masuk ke Akun',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cormorant Garamond',
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          height: 1.1,
                          color: Tea.ink,
                        ),
                      ),
                      const SizedBox(height: 22),
                      label('Email'),
                      TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.username],
                        decoration: const InputDecoration(
                          hintText: 'owner@teatime.id',
                        ),
                        validator: (v) =>
                            RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(v?.trim() ?? '')
                            ? null
                            : 'Masukkan email yang valid.',
                      ),
                      const SizedBox(height: 14),
                      label('Kata Sandi'),
                      TextFormField(
                        controller: password,
                        obscureText: !visible,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => submit(),
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          suffixIcon: IconButton(
                            tooltip: visible
                                ? 'Sembunyikan kata sandi'
                                : 'Tampilkan kata sandi',
                            icon: Icon(
                              visible ? Icons.visibility_off : Icons.visibility,
                              size: 20,
                              color: Tea.brownSoft,
                            ),
                            onPressed: () => setState(() => visible = !visible),
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Isi kata sandi.' : null,
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: busy
                            ? null
                            : () => setState(() => remember = !remember),
                        borderRadius: Tea.radiusSmall,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: remember,
                                  onChanged: busy
                                      ? null
                                      : (v) => setState(
                                          () => remember = v == true,
                                        ),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Ingat saya',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Tea.brownSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            error!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Tea.red,
                            ),
                          ),
                        ),
                      const SizedBox(height: 14),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Tea.brown,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Tea.brownSoft,
                          disabledForegroundColor: Colors.white70,
                        ),
                        onPressed: busy ? null : submit,
                        child: Text(busy ? 'Memproses…' : 'Masuk'),
                      ),
                      TextButton(
                        onPressed: () => showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Bantuan masuk'),
                            content: Text(
                              widget.onDemo != null
                                  ? 'Masuk dengan akun demo yang telah diisi.'
                                  : 'Hubungi pengelola usaha untuk pemulihan akses akun.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Tutup'),
                              ),
                            ],
                          ),
                        ),
                        child: const Text('Lupa kata sandi?'),
                      ),
                      if (widget.onDemo != null)
                        const Center(
                          child: Text(
                            'Demo · data contoh lokal',
                            style: TextStyle(fontSize: 11, color: Tea.muted),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
