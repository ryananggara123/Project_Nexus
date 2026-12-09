import 'package:flutter/material.dart';

import '../../../core/theme/project_nexus_colors.dart';
import '../../auth/data/account_service.dart';
import '../../auth/models/user_role.dart';
import '../../auth/widgets/auth_widgets.dart';
import '../../dashboard/widgets/dashboard_header.dart';
import '../../dashboard/widgets/project_card.dart';

/// Panel Admin Sekolah: membuat akun guru dan mengelola status akun siswa
/// dan guru. Semua data dibaca langsung dari database akun.
class AdminScreen extends StatefulWidget {
  const AdminScreen({
    required this.accounts,
    required this.admin,
    required this.onLogout,
    super.key,
  });

  final AccountService accounts;
  final UserAccount admin;
  final VoidCallback onLogout;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

enum _AdminTab { teachers, students }

class _AdminScreenState extends State<AdminScreen> {
  late final Stream<List<UserAccount>> _users = widget.accounts.watchUsers();
  _AdminTab _tab = _AdminTab.teachers;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<UserAccount>>(
          stream: _users,
          builder: (context, snapshot) {
            final users = snapshot.data ?? const <UserAccount>[];
            final teachers = [
              for (final user in users)
                if (user.role == UserRole.teacher) user,
            ];
            final students = [
              for (final user in users)
                if (user.role == UserRole.student) user,
            ];
            final shown = [
              for (final user
                  in _tab == _AdminTab.teachers ? teachers : students)
                if (_matches(user)) user,
            ];
            return MenuPage(
              header: AppHeader(
                isTeacherView: true,
                subtitle: 'PANEL ADMIN SEKOLAH',
                showOnWideLayout: true,
                onLogout: widget.onLogout,
              ),
              children: [
                HeroBanner(
                  eyebrow: 'ADMIN SEKOLAH',
                  title: 'Kelola akun',
                  subtitle:
                      '${teachers.length} guru · ${students.length} siswa',
                  description:
                      'Buat akun guru dan nonaktifkan akun yang tidak lagi '
                      'dipakai, misalnya siswa yang sudah lulus.',
                  icon: Icons.admin_panel_settings_rounded,
                ),
                const SizedBox(height: 16),
                PillSwitch<_AdminTab>(
                  key: const Key('admin_tabs'),
                  options: const {
                    _AdminTab.teachers: 'Guru',
                    _AdminTab.students: 'Siswa',
                  },
                  selected: _tab,
                  onChanged: (tab) => setState(() => _tab = tab),
                ),
                const SizedBox(height: 14),
                if (_tab == _AdminTab.teachers) ...[
                  FilledButton.icon(
                    key: const Key('admin_add_teacher'),
                    onPressed: _addTeacher,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Tambah akun guru'),
                  ),
                  const SizedBox(height: 14),
                ],
                TextField(
                  key: const Key('admin_search'),
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: _tab == _AdminTab.teachers
                        ? 'Cari nama atau email guru'
                        : 'Cari nama, NIM, atau email siswa',
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                if (!snapshot.hasData && !snapshot.hasError)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (snapshot.hasError)
                  const _Note(
                    'Daftar akun tidak dapat dimuat. Periksa koneksi internet.',
                  )
                else if (shown.isEmpty)
                  _Note(
                    _tab == _AdminTab.teachers
                        ? 'Belum ada akun guru. Tekan "Tambah akun guru".'
                        : 'Belum ada siswa yang cocok.',
                  )
                else
                  for (final user in shown)
                    _AccountTile(account: user, onToggle: () => _toggle(user)),
              ],
            );
          },
        ),
      ),
    );
  }

  bool _matches(UserAccount user) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;
    return '${user.name} ${user.email} ${user.nim ?? ''} ${user.username ?? ''}'
        .toLowerCase()
        .contains(query);
  }

  Future<void> _addTeacher() async {
    final created = await showDialog<String>(
      context: context,
      builder: (context) => _NewTeacherDialog(accounts: widget.accounts),
    );
    if (created == null || !mounted) return;
    _showMessage(
      'Akun guru $created dibuat. Berikan email dan kata sandi awal kepada '
      'guru tersebut.',
    );
  }

  Future<void> _toggle(UserAccount user) async {
    final deactivate = user.active;
    if (deactivate) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Nonaktifkan akun?'),
          content: Text(
            '${user.name} tidak akan dapat masuk sampai akunnya diaktifkan '
            'kembali. Data proyek dan karyanya tetap tersimpan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              key: const Key('admin_confirm_deactivate'),
              style: FilledButton.styleFrom(
                backgroundColor: ProjectNexusColors.error,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Nonaktifkan'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    try {
      await widget.accounts.setActive(user, !deactivate);
      if (mounted) {
        _showMessage(
          deactivate
              ? 'Akun ${user.name} dinonaktifkan.'
              : 'Akun ${user.name} diaktifkan kembali.',
        );
      }
    } on AccountException catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  void _showMessage(String text) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: ProjectNexusColors.muted),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.account, required this.onToggle});

  final UserAccount account;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final details = [
      account.email,
      if (account.nim case final nim?) 'NIM $nim',
    ].join(' · ');
    return Card(
      key: Key('admin_account_${account.email}'),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          children: [
            PersonAvatar(account.name, radius: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ProjectNexusColors.muted,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  StatusPill(
                    label: account.active ? 'Aktif' : 'Nonaktif',
                    color: account.active
                        ? ProjectNexusColors.success
                        : ProjectNexusColors.error,
                  ),
                ],
              ),
            ),
            TextButton(
              key: Key('admin_toggle_${account.email}'),
              onPressed: onToggle,
              style: TextButton.styleFrom(
                foregroundColor: account.active
                    ? ProjectNexusColors.error
                    : ProjectNexusColors.teal,
              ),
              child: Text(account.active ? 'Nonaktifkan' : 'Aktifkan'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Form admin untuk membuat akun guru dengan kata sandi awal.
class _NewTeacherDialog extends StatefulWidget {
  const _NewTeacherDialog({required this.accounts});

  final AccountService accounts;

  @override
  State<_NewTeacherDialog> createState() => _NewTeacherDialogState();
}

class _NewTeacherDialogState extends State<_NewTeacherDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.accounts.createTeacher(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      if (mounted) Navigator.pop(context, _name.text.trim());
    } on AccountException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Tambah akun guru'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('teacher_name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama lengkap'),
              validator: (value) => (value ?? '').trim().length < 3
                  ? 'Masukkan nama lengkap guru.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('teacher_email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                helperText:
                    'Gunakan email aktif agar guru dapat mengatur '
                    'ulang kata sandi.',
                helperMaxLines: 2,
              ),
              validator: (value) =>
                  RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch((value ?? '').trim())
                  ? null
                  : 'Masukkan alamat email yang valid.',
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('teacher_password'),
              controller: _password,
              decoration: const InputDecoration(
                labelText: 'Kata sandi awal',
                helperText:
                    'Minimal 6 karakter. Guru dapat menggantinya '
                    'lewat "Lupa kata sandi?".',
                helperMaxLines: 2,
              ),
              validator: (value) => (value ?? '').length < 6
                  ? 'Kata sandi minimal 6 karakter.'
                  : null,
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(
                error,
                style: const TextStyle(color: ProjectNexusColors.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('teacher_save'),
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'Menyimpan…' : 'Buat akun'),
        ),
      ],
    );
  }
}
