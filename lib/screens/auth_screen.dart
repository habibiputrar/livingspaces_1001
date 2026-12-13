import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/content_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.auth, this.setupMessage});

  final FirebaseAuth? auth;
  final String? setupMessage;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _register = false;
  bool _showPassword = false;
  bool _showConfirmation = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _changeMode(bool register) {
    FocusScope.of(context).unfocus();
    _form.currentState?.reset();
    _password.clear();
    _confirmation.clear();
    setState(() {
      _register = register;
      _showPassword = false;
      _showConfirmation = false;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final auth = widget.auth;
    if (auth == null || _submitting || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      final password = _password.text;
      if (_register) {
        await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await auth.signInWithEmailAndPassword(email: email, password: password);
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(
          () => _error = switch (error.code) {
            'invalid-email' => 'Alamat email tidak valid.',
            'invalid-credential' ||
            'wrong-password' ||
            'user-not-found' => 'Email atau kata sandi salah.',
            'email-already-in-use' =>
              'Email tidak dapat digunakan untuk mendaftar.',
            'weak-password' => 'Kata sandi belum memenuhi ketentuan.',
            'network-request-failed' =>
              'Periksa koneksi internet dan coba lagi.',
            'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
            _ => 'Autentikasi gagal. Coba lagi.',
          },
        );
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Autentikasi gagal. Coba lagi.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final message = _error ?? widget.setupMessage;
    final actionLabel = _register ? 'Daftar' : 'Masuk';
    return PopScope(
      canPop: !_register && !_submitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _register && !_submitting) _changeMode(false);
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AutofillGroup(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: BrandLogo()),
                        const SizedBox(height: 24),
                        PageHeading(
                          _register ? 'Buat akun' : 'Masuk',
                          subtitle: _register
                              ? 'Daftar untuk membuat koleksi pribadi'
                              : 'Masuk untuk menyimpan dekorasi pilihan',
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _email,
                          enabled: !_submitting,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            hintText: 'nama@email.com',
                          ),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.email],
                          validator: (text) {
                            final value = text?.trim() ?? '';
                            if (value.isEmpty) return 'Masukkan email.';
                            if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(value)) {
                              return 'Masukkan alamat email yang valid.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _password,
                          enabled: !_submitting,
                          obscureText: !_showPassword,
                          autocorrect: false,
                          enableSuggestions: false,
                          autofillHints: [
                            _register
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          textInputAction: _register
                              ? TextInputAction.next
                              : TextInputAction.done,
                          onFieldSubmitted: _register ? null : (_) => _submit(),
                          decoration: _passwordDecoration(
                            'Kata sandi',
                            'Minimal 6 karakter',
                            _showPassword,
                            () =>
                                setState(() => _showPassword = !_showPassword),
                          ),
                          validator: (text) => (text?.length ?? 0) < 6
                              ? 'Masukkan minimal 6 karakter.'
                              : null,
                        ),
                        if (_register) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmation,
                            enabled: !_submitting,
                            obscureText: !_showConfirmation,
                            autocorrect: false,
                            enableSuggestions: false,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            decoration: _passwordDecoration(
                              'Konfirmasi kata sandi',
                              'Ulangi kata sandi',
                              _showConfirmation,
                              () => setState(
                                () => _showConfirmation = !_showConfirmation,
                              ),
                            ),
                            validator: (text) =>
                                text == null ||
                                    text.isEmpty ||
                                    text != _password.text
                                ? 'Konfirmasi kata sandi harus sama.'
                                : null,
                          ),
                        ],
                        if (message != null) ...[
                          const SizedBox(height: 12),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              message,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _submitting || widget.auth == null
                              ? null
                              : _submit,
                          child: _submitting
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(actionLabel),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _register
                                  ? 'Sudah punya akun?'
                                  : 'Belum punya akun?',
                            ),
                            TextButton(
                              onPressed: _submitting
                                  ? null
                                  : () => _changeMode(!_register),
                              child: Text(_register ? 'Masuk' : 'Daftar'),
                            ),
                          ],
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

  InputDecoration _passwordDecoration(
    String label,
    String hint,
    bool visible,
    VoidCallback toggle,
  ) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: IconButton(
        tooltip: visible ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
        icon: Icon(
          visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
        onPressed: _submitting ? null : toggle,
      ),
    );
  }
}
