import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:project_nexus/core/cloud/cloud_store.dart';
import 'package:project_nexus/features/auth/models/user_role.dart';
import 'package:project_nexus/features/dashboard/models/dashboard_models.dart';
import 'package:project_nexus/features/dashboard/models/project_workflow_store.dart';
import 'package:project_nexus/features/dashboard/screens/dashboard_screen.dart';
import 'package:project_nexus/features/discussion/models/team_chat_store.dart';
import 'package:project_nexus/features/getting_started/getting_started.dart';
import 'package:project_nexus/features/notifications/models/app_notification.dart';
import 'package:project_nexus/features/notifications/models/notification_store.dart';
import 'package:project_nexus/features/talent/models/talent_profile.dart';
import 'package:project_nexus/features/talent/models/talent_store.dart';
import 'package:project_nexus/features/dashboard/models/team_work_store.dart';
import 'package:project_nexus/features/competitions/models/competition_store.dart';

import 'fixtures/sample_data.dart';

const _tari = ProjectListing(
  id: 'project-tari',
  title: 'Tari Kreasi Nusantara',
  leader: 'Ryan Anggara Deki',
  event: 'FLS2N Tari Kreasi',
  description: 'Tari kreasi berkelompok.',
  skills: ['Tari', 'Koreografi'],
  teacherName: 'Siti Rahmawati',
  statusAcc: 'pending',
  recruitmentOpen: false,
);

void main() {
  group('Direktori Siswa', () {
    test('lists other students, best skill match first', () {
      final store = TalentStore(seed: sampleSeed);
      final directory = store.directoryFor(
        'Siti Aminah',
        neededSkills: const ['tari', 'Riset'],
      );
      expect(directory.map((t) => t.name), isNot(contains('Siti Aminah')));
      expect(directory.first.name, 'Nadia Putri');
      expect(directory.first.matchingSkills(const ['tari', 'Riset']), [
        'Riset',
        'Tari',
      ]);
    });

    test('a published profile reaches other devices', () async {
      final cloud = MemoryCloudStore();
      final ryan = TalentStore(seed: sampleSeed)..startSync(cloud);
      final budi = TalentStore(seed: sampleSeed)..startSync(cloud);
      addTearDown(ryan.dispose);
      addTearDown(budi.dispose);
      await pumpEventQueue();
      // Pada mode cloud hanya siswa sungguhan yang tampil.
      expect(budi.profiles, isEmpty);

      ryan.publish(
        const TalentProfile(
          name: 'Ryan Anggara Deki',
          bio: 'Suka fotografi.',
          skills: ['Fotografi'],
        ),
      );
      await pumpEventQueue();
      expect(budi.byName('ryan anggara deki')?.skills, ['Fotografi']);
      expect(
        cloud.documents(TalentStore.collection).single['id'],
        'ryan-anggara-deki',
      );
    });

    test('invites are remembered per project and student', () {
      final store = TalentStore(seed: sampleSeed)
        ..markInvited('p1', 'Nadia Putri');
      expect(store.wasInvited('p1', 'nadia putri'), isTrue);
      expect(store.wasInvited('p2', 'Nadia Putri'), isFalse);
      expect(store.invitesSent, 1);
    });
  });

  group('Diskusi tim', () {
    test('messages are shared between team members', () async {
      final cloud = MemoryCloudStore();
      final ryan = TeamChatStore()..startSync(cloud);
      final nadia = TeamChatStore()..startSync(cloud);
      addTearDown(ryan.dispose);
      addTearDown(nadia.dispose);
      ryan.watch('project-tari');
      nadia.watch('project-tari');
      await pumpEventQueue();

      expect(
        ryan.send(projectId: 'project-tari', sender: 'Ryan', text: '  '),
        isFalse,
      );
      ryan.send(
        projectId: 'project-tari',
        sender: 'Ryan Anggara Deki',
        text: ' Latihan Sabtu jam 8 ya. ',
      );
      await pumpEventQueue();
      final received = nadia.messagesFor('project-tari');
      expect(received.single.text, 'Latihan Sabtu jam 8 ya.');
      expect(received.single.sender, 'Ryan Anggara Deki');
      // Pesan proyek lain tidak ikut.
      expect(nadia.messagesFor('sample-water-iot'), isEmpty);
    });
  });

  group('Langkah memulai', () {
    test('counts finished steps without points or levels', () {
      final fresh = startStepsFor(const StartFacts());
      expect(fresh.completed, 0);
      expect(fresh.steps, hasLength(6));
      expect(fresh.next?.id, 'profile');
      expect(fresh.isComplete, isFalse);

      final active = startStepsFor(
        const StartFacts(
          profileComplete: true,
          hasPhoto: true,
          appliedOrSubmitted: true,
        ),
      );
      expect(active.completed, 3);
      expect(active.fraction, 0.5);
      expect(active.next?.id, 'team');
      expect(active.next?.target, StartTarget.feed);

      final done = startStepsFor(
        const StartFacts(
          profileComplete: true,
          hasPhoto: true,
          appliedOrSubmitted: true,
          joinedTeam: true,
          finishedTask: true,
          addedWork: true,
        ),
      );
      expect(done.isComplete, isTrue);
      expect(done.next, isNull);
    });
  });

  group('layar', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<(ProjectWorkflowStore, NotificationStore, TalentStore)> openAsRyan(
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      final notifications = NotificationStore();
      final talents = TalentStore(seed: sampleSeed);
      final store = ProjectWorkflowStore(
        seed: sampleSeed,
        notifications: notifications,
      );
      store.submit(
        _tari,
        submitterName: 'Ryan Anggara Deki',
        role: UserRole.student,
      );
      store.review(
        _tari,
        status: 'approved',
        reviewerName: 'Siti Rahmawati',
        role: UserRole.teacher,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: DashboardScreen(
            role: UserRole.student,
            studentName: 'Ryan Anggara Deki',
            profileDetails: ryanProfile,
            teachers: sampleTeachers,
            teamStore: TeamWorkStore(seed: sampleSeed),
            competitionStore: CompetitionStore(seed: sampleSeed),
            onLogout: () {},
            projectStore: store,
            notificationStore: notifications,
            talentStore: talents,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (store, notifications, talents);
    }

    testWidgets('leader invites a dancer from the talent directory', (
      tester,
    ) async {
      final (_, notifications, talents) = await openAsRyan(tester);
      expect(find.byKey(const Key('getting_started_card')), findsOneWidget);
      // Tidak ada lagi poin, level, atau lencana.
      expect(find.textContaining('XP'), findsNothing);
      expect(find.textContaining('Level'), findsNothing);
      // Profil Ryan ikut tampil di direktori untuk siswa lain.
      expect(talents.byName('Ryan Anggara Deki'), isNotNull);

      await tester.ensureVisible(
        find.byKey(const Key('open_talent_directory')),
      );
      await tester.tap(find.byKey(const Key('open_talent_directory')));
      await tester.pumpAndSettle();
      expect(find.text('Direktori Siswa'), findsOneWidget);

      // Proyek tari terpilih otomatis, penari paling cocok di atas.
      final invite = find.byKey(const Key('invite_nadia-putri'));
      await tester.ensureVisible(invite);
      await tester.tap(invite);
      await tester.pumpAndSettle();

      final received = notifications.notificationsFor('Nadia Putri').single;
      expect(received.type, NotificationType.teamInvite);
      expect(received.body, contains('Tari Kreasi Nusantara'));
      expect(find.text('Sudah diajak'), findsOneWidget);
      // Siswa yang menutup ajakan tidak dapat diajak.
      await tester.ensureVisible(find.byKey(const Key('invite_aulia-rahma')));
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('invite_aulia-rahma')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('team members chat in the workspace', (tester) async {
      await openAsRyan(tester);
      await tester.tap(find.text('Workspace'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('workspace_discussion')));
      await tester.pumpAndSettle();
      expect(find.text('Diskusi tim'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('discussion_input')),
        'Halo tim!',
      );
      await tester.tap(find.byKey(const Key('discussion_send')));
      await tester.pumpAndSettle();
      expect(find.text('Halo tim!'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Ryan: Halo tim!'), findsOneWidget);
    });

    testWidgets('getting started points to the next step', (tester) async {
      await openAsRyan(tester);
      // Profil Ryan sudah lengkap, tetapi foto profil belum dipasang.
      expect(find.textContaining('dari 6 selesai'), findsOneWidget);
      expect(find.text('Pasang foto profil'), findsOneWidget);

      await tester.tap(find.byKey(const Key('getting_started_all')));
      await tester.pumpAndSettle();
      expect(find.text('Selesai'), findsWidgets);
      await tester.tap(find.byKey(const Key('start_open_photo')));
      await tester.pumpAndSettle();
      // Tombol membuka Profil, tempat foto diunggah.
      expect(find.text('Riwayat Prestasi'), findsOneWidget);
    });
  });
}
