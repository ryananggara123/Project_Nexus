import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:project_nexus/core/cloud/cloud_store.dart';
import 'package:project_nexus/features/admin/screens/admin_screen.dart';
import 'package:project_nexus/features/auth/data/account_service.dart';
import 'package:project_nexus/features/auth/data/cloud_account_service.dart';
import 'package:project_nexus/features/auth/models/user_role.dart';

import 'support/memory_auth_backend.dart';

void main() {
  group('admin sekolah (cloud)', () {
    late MemoryCloudStore cloud;
    late MemoryAuthBackend auth;
    late CloudAccountService accounts;
    late UserAccount admin;

    setUp(() async {
      cloud = MemoryCloudStore();
      auth = MemoryAuthBackend();
      accounts = CloudAccountService(auth: auth, cloud: cloud);
      // Admin pertama dibuat lewat skrip langsung di database.
      final uid = await auth.createUser('admin@school.id', 'admin12345');
      await cloud.set(CloudAccountService.usersCollection, uid, {
        'fullName': 'Admin Sekolah',
        'role': 'admin',
        'email': 'admin@school.id',
      });
      await auth.signOut();
      admin = await accounts.signIn(
        role: UserRole.admin,
        identifier: 'admin@school.id',
        password: 'admin12345',
      );
    });

    test('admin creates a teacher account and stays signed in', () async {
      await accounts.createTeacher(
        name: 'Dewi Lestari',
        email: 'Dewi@Sekolah.sch.id',
        password: 'guru12345',
      );

      // Admin tidak ikut keluar setelah membuat akun guru.
      expect(await auth.currentUserId(), admin.id);
      expect(await accounts.teacherNames(), ['Dewi Lestari']);
      final users = await accounts.watchUsers().first;
      expect(
        users.map((user) => (user.name, user.role)),
        containsAll([
          ('Admin Sekolah', UserRole.admin),
          ('Dewi Lestari', UserRole.teacher),
        ]),
      );

      await accounts.signOut();
      final teacher = await accounts.signIn(
        role: UserRole.teacher,
        identifier: 'dewi@sekolah.sch.id',
        password: 'guru12345',
      );
      expect(teacher.name, 'Dewi Lestari');
    });

    test('a deactivated account cannot sign in', () async {
      await accounts.createTeacher(
        name: 'Dewi Lestari',
        email: 'dewi@sekolah.sch.id',
        password: 'guru12345',
      );
      final teacher = (await accounts.watchUsers().first).firstWhere(
        (user) => user.role == UserRole.teacher,
      );
      await accounts.setActive(teacher, false);

      // Hanya kolom status yang berubah.
      final document = cloud
          .documents(CloudAccountService.usersCollection)
          .firstWhere((json) => json['fullName'] == 'Dewi Lestari');
      expect(document['status'], 'inactive');
      expect(document['role'], 'teacher');
      expect(await accounts.teacherNames(), isEmpty);

      await accounts.signOut();
      await expectLater(
        accounts.signIn(
          role: UserRole.teacher,
          identifier: 'dewi@sekolah.sch.id',
          password: 'guru12345',
        ),
        throwsA(
          isA<AccountException>().having(
            (error) => error.message,
            'message',
            inactiveMessage,
          ),
        ),
      );
    });

    test('password reset finds the email from a NIM', () async {
      await accounts.signOut();
      await accounts.register((
        fullName: 'Aulia Rahma',
        nim: '2413025001',
        username: 'aulia',
        email: 'aulia@school.id',
        password: 'password123',
      ));
      await accounts.resetPassword('2413025001');
      await accounts.resetPassword('AULIA');
      expect(auth.resetRequests, ['aulia@school.id', 'aulia@school.id']);
      await expectLater(
        accounts.resetPassword('9999999999'),
        throwsA(isA<AccountException>()),
      );
    });
  });

  group('panel admin', () {
    late LocalAccountService accounts;

    setUp(() {
      accounts = LocalAccountService(
        demoAccounts: const [
          UserAccount(
            name: 'Admin Sekolah',
            role: UserRole.admin,
            email: 'admin@school.id',
          ),
          UserAccount(
            name: 'Arya',
            role: UserRole.student,
            email: 'arya@school.id',
            nim: '2413020002',
          ),
        ],
      );
    });

    Future<void> openPanel(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: AdminScreen(
            accounts: accounts,
            admin: const UserAccount(
              name: 'Admin Sekolah',
              role: UserRole.admin,
              email: 'admin@school.id',
            ),
            onLogout: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('admin adds a teacher from the panel', (tester) async {
      await openPanel(tester);
      expect(
        find.text('Belum ada akun guru. Tekan "Tambah akun guru".'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('admin_add_teacher')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('teacher_name')),
        'Dewi Lestari',
      );
      await tester.enterText(
        find.byKey(const Key('teacher_email')),
        'dewi@sekolah.sch.id',
      );
      await tester.enterText(
        find.byKey(const Key('teacher_password')),
        'guru12345',
      );
      await tester.tap(find.byKey(const Key('teacher_save')));
      await tester.pumpAndSettle();

      expect(find.text('Dewi Lestari'), findsOneWidget);
      expect(await accounts.teacherNames(), ['Dewi Lestari']);
    });

    testWidgets('admin deactivates a student', (tester) async {
      await openPanel(tester);
      await tester.tap(find.text('Siswa'));
      await tester.pumpAndSettle();
      expect(find.text('Arya'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_toggle_arya@school.id')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('admin_confirm_deactivate')));
      await tester.pumpAndSettle();

      expect(find.text('Nonaktif'), findsOneWidget);
      expect(find.text('Aktifkan'), findsOneWidget);
      await expectLater(
        accounts.signIn(
          role: UserRole.student,
          identifier: 'arya@school.id',
          password: 'password123',
        ),
        throwsA(isA<AccountException>()),
      );
    });
  });
}
