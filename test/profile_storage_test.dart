import 'package:flutter_test/flutter_test.dart';

import 'package:project_nexus/core/cloud/cloud_store.dart';
import 'package:project_nexus/core/storage/local_database.dart';
import 'package:project_nexus/features/auth/data/account_service.dart';
import 'package:project_nexus/features/auth/data/cloud_account_service.dart';
import 'package:project_nexus/features/auth/models/profile_details.dart';
import 'package:project_nexus/features/auth/models/user_role.dart';

import 'fixtures/sample_data.dart';
import 'support/memory_auth_backend.dart';

const _debat = ProfileDetails(
  bio: 'Aktif di klub debat sekolah.',
  institution: 'SMA Negeri 1',
  skills: ['Debat', 'Public Speaking', 'Penulis'],
  interests: ['Bahasa & Debat'],
  weeklyHours: 5,
);

void main() {
  group('mode cloud', () {
    late MemoryCloudStore cloud;
    late CloudAccountService accounts;

    setUp(() async {
      cloud = MemoryCloudStore();
      accounts = CloudAccountService(auth: MemoryAuthBackend(), cloud: cloud);
      await accounts.register((
        fullName: 'Aulia Rahma',
        nim: '2413025001',
        username: 'aulia',
        email: 'aulia@school.id',
        password: 'password123',
      ));
    });

    Future<UserAccount> signIn() => accounts.signIn(
      role: UserRole.student,
      identifier: 'aulia',
      password: 'password123',
    );

    test('a new student starts with an empty profile', () async {
      final account = await signIn();
      expect(account.details.isEmpty, isTrue);
    });

    test('the profile is saved on the account and loaded on sign in', () async {
      final saved = await accounts.saveProfile(await signIn(), _debat);
      expect(saved.details.skills, _debat.skills);

      final document = cloud.documents(CloudAccountService.usersCollection);
      expect(document.single['profile'], _debat.toJson());
      // Nama, peran, dan email tidak berubah.
      expect(document.single['fullName'], 'Aulia Rahma');
      expect(document.single['role'], 'student');

      await accounts.signOut();
      final again = await signIn();
      expect(again.details.bio, 'Aktif di klub debat sekolah.');
      expect(again.details.weeklyHours, 5);
    });

    test('a second account with the same name is refused', () async {
      Future<void> register(String name, String email, String nim) =>
          accounts.register((
            fullName: name,
            nim: nim,
            username: 'u$nim',
            email: email,
            password: 'password123',
          ));

      await expectLater(
        register('  aulia   RAHMA ', 'aulia2@school.id', '2413025002'),
        throwsA(
          isA<AccountException>()
              .having((e) => e.field, 'field', AccountField.name)
              .having((e) => e.message, 'message', duplicateNameMessage),
        ),
      );
      // Akun yang sempat dibuat dihapus lagi, jadi email tetap dapat dipakai.
      await register('Aulia Rahmawati', 'aulia2@school.id', '2413025002');
      expect(
        cloud.documents(CloudAccountService.usersCollection),
        hasLength(2),
      );
    });

    test('teachers come from accounts with the teacher role', () async {
      await cloud.set(CloudAccountService.usersCollection, 'uid-guru-2', {
        'fullName': 'Siti Rahmawati',
        'role': 'teacher',
        'email': 'siti@school.id',
      });
      await cloud.set(CloudAccountService.usersCollection, 'uid-guru-1', {
        'fullName': 'Budi Santoso',
        'role': 'teacher',
        'email': 'budi@school.id',
      });
      expect(await accounts.teacherNames(), ['Budi Santoso', 'Siti Rahmawati']);
    });
  });

  group('mode lokal', () {
    test('without demo accounts nobody can sign in as a teacher', () async {
      final accounts = LocalAccountService();
      expect(await accounts.teacherNames(), isEmpty);
      expect(
        () => accounts.signIn(
          role: UserRole.teacher,
          identifier: 'budi@school.id',
          password: 'apa saja',
        ),
        throwsA(isA<AccountException>()),
      );
      // Siswa juga harus mendaftar terlebih dahulu.
      expect(
        () => accounts.signIn(
          role: UserRole.student,
          identifier: 'ryan@school.id',
          password: 'apa saja',
        ),
        throwsA(isA<AccountException>()),
      );
    });

    test('the profile survives a restart through the local database', () async {
      final database = LocalDatabase(MemoryKeyValueStore());
      final first = LocalAccountService(
        database: database,
        demoAccounts: sampleAccounts,
      );
      final ryan = await first.signIn(
        role: UserRole.student,
        identifier: 'ryan@school.id',
        password: 'password123',
      );
      await first.saveProfile(ryan, _debat);

      final reopened = LocalAccountService(
        database: database,
        demoAccounts: sampleAccounts,
      );
      final again = await reopened.signIn(
        role: UserRole.student,
        identifier: 'ryan@school.id',
        password: 'password123',
      );
      expect(again.details.bio, 'Aktif di klub debat sekolah.');
      expect(await reopened.teacherNames(), sampleTeachers);
    });
  });
}
