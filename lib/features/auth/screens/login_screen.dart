import 'package:flutter/material.dart';

import '../../../core/theme/project_nexus_colors.dart';
import '../data/account_service.dart';
import '../models/user_role.dart';
import '../widgets/auth_widgets.dart';
import 'registration_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.accounts,
    required this.onSignedIn,
    super.key,
  });

  final AccountService accounts;
  final ValueChanged<UserAccount> onSignedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _selectedRole = UserRole.student;
  bool _obscurePassword = true;
  bool _busy = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = _selectedRole == UserRole.student;

    return Scaffold(
      backgroundColor: ProjectNexusColors.background,
      body: AuthBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: BrandMark(onDark: true),
                      ),
                      const SizedBox(height: 32),
                      const AuthHeading(
                        title: 'Selamat datang kembali!',
                        subtitle: 'Masuk untuk melanjutkan kolaborasi timmu.',
                        onDark: true,
                      ),
                      const SizedBox(height: 28),
                      AuthCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PillSwitch<UserRole>(
                              key: const Key('login_role_selector'),
                              options: const {
                                UserRole.student: 'Siswa',
                                UserRole.teacher: 'Guru',
                                UserRole.admin: 'Admin',
                              },
                              selected: _selectedRole,
                              onChanged: (role) =>
                                  setState(() => _selectedRole = role),
                            ),
                            const SizedBox(height: 24),
                            FieldLabel(
                              isStudent
                                  ? 'Email, NIM, atau username'
                                  : 'Email sekolah',
                            ),
                            TextFormField(
                              key: const Key('login_email'),
                              controller: _identifierController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              autofillHints: const [AutofillHints.username],
                              decoration: InputDecoration(
                                hintText: isStudent
                                    ? 'contoh: 2413020001'
                                    : 'nama@sekolah.sch.id',
                                prefixIcon: Icon(
                                  isStudent
                                      ? Icons.person_outline_rounded
                                      : Icons.mail_outline_rounded,
                                  size: 20,
                                ),
                              ),
                              validator: (value) {
                                final identifier = value?.trim() ?? '';
                                if (identifier.isEmpty) {
                                  return isStudent
                                      ? 'Masukkan email, NIM, atau username.'
                                      : 'Masukkan alamat email yang valid.';
                                }
                                if (!isStudent) {
                                  if (!_isValidEmail(identifier)) {
                                    return 'Masukkan alamat email yang valid.';
                                  }
                                } else if (!_isValidStudentIdentifier(
                                  identifier,
                                )) {
                                  return 'Masukkan email, NIM, atau username yang valid.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            const FieldLabel('Kata sandi'),
                            TextFormField(
                              key: const Key('login_password'),
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                hintText: 'Minimal 6 karakter',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 20,
                                ),
                                suffixIcon: PasswordVisibilityButton(
                                  obscured: _obscurePassword,
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if ((value ?? '').length < 6) {
                                  return 'Kata sandi minimal 6 karakter.';
                                }
                                return null;
                              },
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                key: const Key('forgot_password'),
                                onPressed: _busy ? null : _forgotPassword,
                                child: const Text('Lupa kata sandi?'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              key: const Key('login_submit'),
                              onPressed: _busy ? null : _submit,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                              ),
                              child: _busy
                                  ? const SizedBox.square(
                                      dimension: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Masuk'),
                            ),
                            const SizedBox(height: 16),
                            if (isStudent)
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text(
                                    'Belum punya akun?',
                                    style: TextStyle(
                                      color: ProjectNexusColors.muted,
                                      fontSize: 14,
                                    ),
                                  ),
                                  TextButton(
                                    key: const Key('open_registration'),
                                    onPressed: _openRegistration,
                                    child: const Text('Daftar'),
                                  ),
                                ],
                              )
                            else
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  'Akun guru dan admin dikelola oleh admin sekolah.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: ProjectNexusColors.muted,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                          ],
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
    );
  }

  Future<void> _openRegistration() async {
    final registration = await Navigator.of(context).push<StudentRegistration>(
      MaterialPageRoute(
        builder: (context) => RegistrationScreen(accounts: widget.accounts),
      ),
    );
    if (registration == null || !mounted) return;

    setState(() {
      _selectedRole = UserRole.student;
      _identifierController.text = registration.nim;
    });
    _showMessage(
      const SnackBar(
        content: Text(
          'Akun berhasil dibuat. Masuk menggunakan NIM atau username.',
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _busy = true);
    try {
      final account = await widget.accounts.signIn(
        role: _selectedRole,
        identifier: _identifierController.text,
        password: _passwordController.text,
      );
      if (mounted) widget.onSignedIn(account);
    } on AccountException catch (error) {
      if (mounted) _showMessage(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Mengirim tautan pembuatan kata sandi baru ke email akun.
  Future<void> _forgotPassword() async {
    final identifier = await showDialog<String>(
      context: context,
      builder: (context) =>
          _ForgotPasswordDialog(initial: _identifierController.text.trim()),
    );
    if (identifier == null || identifier.isEmpty || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.accounts.resetPassword(identifier);
      if (mounted) {
        _showMessage(
          const SnackBar(
            content: Text(
              'Tautan untuk membuat kata sandi baru telah dikirim ke email '
              'akunmu. Periksa juga folder spam.',
            ),
          ),
        );
      }
    } on AccountException catch (error) {
      if (mounted) _showMessage(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(SnackBar message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(message);
  }

  bool _isValidEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }

  bool _isValidStudentIdentifier(String value) {
    return _isValidEmail(value) ||
        RegExp(r'^\d{6,20}$').hasMatch(value) ||
        RegExp(r'^[a-zA-Z0-9._-]{3,30}$').hasMatch(value);
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({required this.initial});

  final String initial;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lupa kata sandi'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masukkan email, NIM, atau username akunmu. Tautan untuk membuat '
            'kata sandi baru akan dikirim ke email yang terdaftar.',
            style: TextStyle(color: ProjectNexusColors.muted, height: 1.45),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('forgot_identifier'),
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'Email, NIM, atau username',
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
            ),
            onSubmitted: (value) => Navigator.pop(context, value.trim()),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('forgot_submit'),
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Kirim tautan'),
        ),
      ],
    );
  }
}
