// Data contoh khusus pengujian. Aplikasi sendiri tidak memuat data karangan;
// semua data aplikasi berasal dari database.
import 'package:flutter/material.dart';

import 'package:project_nexus/core/cloud/cloud_store.dart';
import 'package:project_nexus/core/storage/seed_data.dart';
import 'package:project_nexus/features/auth/data/account_service.dart';
import 'package:project_nexus/features/auth/models/profile_details.dart';
import 'package:project_nexus/features/auth/models/user_role.dart';
import 'package:project_nexus/features/competitions/models/competition.dart';
import 'package:project_nexus/features/dashboard/models/dashboard_models.dart';
import 'package:project_nexus/features/dashboard/models/portfolio_item.dart';
import 'package:project_nexus/features/dashboard/models/project_application.dart';
import 'package:project_nexus/features/dashboard/models/workspace_task.dart';
import 'package:project_nexus/features/discussion/models/team_message.dart';
import 'package:project_nexus/features/talent/models/talent_profile.dart';

const sampleProjects = [
  ProjectListing(
    id: 'sample-garden',
    title: 'Draf Sistem Kebun Sekolah',
    leader: 'Nadia Putri',
    event: 'Proyek Inovasi Sekolah',
    description:
        'Rancangan kebun sekolah dengan pemantauan kelembapan tanah sederhana.',
    skills: ['Riset', 'Flutter'],
    teacherName: 'Budi Santoso',
    statusAcc: 'pending',
    recruitmentOpen: false,
    difficulty: ProjectDifficulty.beginner,
    weeklyHours: 2,
    firstStep: 'Amati kondisi kebun sekolah dan catat masalah yang ditemukan.',
  ),
  ProjectListing(
    id: 'sample-water-iot',
    title: 'Aplikasi Pemantau Kualitas Air IoT',
    leader: 'Nadia Putri',
    event: 'Olimpiade Sains Nasional',
    description: 'Membangun perangkat IoT dan aplikasi untuk memantau kualitas air secara real-time.',
    skills: ['Flutter', 'IoT', 'UI/UX'],
    teacherName: 'Budi Santoso',
    statusAcc: 'approved',
    recruitmentOpen: true,
    difficulty: ProjectDifficulty.intermediate,
    weeklyHours: 5,
    firstStep: 'Petakan sumber air dan tentukan titik pengukuran.',
  ),
  ProjectListing(
    id: 'sample-library',
    title: 'Sistem Informasi Perpustakaan',
    leader: 'Siti Aminah',
    event: 'Lomba Inovasi Digital',
    description: 'Merancang pengalaman peminjaman buku yang lebih mudah untuk warga sekolah.',
    skills: ['Flutter', 'UI/UX', 'Basis Data'],
    teacherName: 'Siti Rahmawati',
    statusAcc: 'approved',
    recruitmentOpen: true,
    difficulty: ProjectDifficulty.beginner,
    weeklyHours: 3,
    firstStep: 'Wawancarai satu pengguna tentang pengalaman meminjam buku.',
  ),
  ProjectListing(
    id: 'sample-local-history',
    title: 'Peta Cerita Sejarah Lokal',
    leader: 'Rizky Ramadhan',
    event: 'Kompetisi Riset Pelajar',
    description: 'Mengumpulkan cerita sejarah sekitar sekolah dalam peta digital interaktif.',
    skills: ['Riset', 'Penulis', 'Desain'],
    teacherName: 'Budi Santoso',
    statusAcc: 'approved',
    recruitmentOpen: true,
    difficulty: ProjectDifficulty.beginner,
    weeklyHours: 2,
    firstStep: 'Kumpulkan satu cerita sejarah dari warga sekitar sekolah.',
  ),
];

const sampleApplications = [
  ProjectApplication(
    id: 'sample-water-iot__ryan-anggara-deki',
    projectId: 'sample-water-iot',
    applicantName: 'Ryan Anggara Deki',
    status: ProjectApplicationStatus.accepted,
    skills: ['Flutter', 'UI/UX', 'Prototyping', 'Kolaborasi'],
  ),
  ProjectApplication(
    id: 'sample-water-iot__rizky-ramadhan',
    projectId: 'sample-water-iot',
    applicantName: 'Rizky Ramadhan',
    status: ProjectApplicationStatus.accepted,
    skills: ['Riset', 'Penulis', 'Desain'],
  ),
];

const sampleWorkspaceTasks = {
  'sample-water-iot': [
    WorkspaceTask(
      title: 'Riset parameter kualitas air',
      assignee: 'Rizky Ramadhan',
      dueLabel: 'Hari ini',
      status: WorkspaceTaskStatus.done,
    ),
    WorkspaceTask(
      title: 'Menyusun rancangan sensor IoT',
      assignee: 'Nadia Putri',
      dueLabel: 'Besok',
      status: WorkspaceTaskStatus.inProgress,
    ),
    WorkspaceTask(
      title: 'Membuat tampilan dashboard aplikasi',
      assignee: 'Ryan Anggara Deki',
      dueLabel: '12 Okt 2026',
      status: WorkspaceTaskStatus.inProgress,
    ),
    WorkspaceTask(
      title: 'Menghubungkan data sensor ke aplikasi',
      assignee: 'Ryan Anggara Deki',
      dueLabel: '15 Okt 2026',
      status: WorkspaceTaskStatus.todo,
    ),
    WorkspaceTask(
      title: 'Menyiapkan bahan presentasi proyek',
      assignee: 'Nadia Putri',
      dueLabel: '18 Okt 2026',
      status: WorkspaceTaskStatus.todo,
    ),
  ],
};

const samplePortfolioItems = [
  PortfolioItem(
    owner: 'Ryan Anggara Deki',
    title: 'Aplikasi Jadwal Kelas',
    category: 'Mobile Development',
    description: 'Aplikasi Flutter untuk membantu siswa melihat jadwal dan pengingat kelas.',
    year: '2026',
    icon: Icons.phone_android_rounded,
    color: Color(0xFF087E8B),
  ),
  PortfolioItem(
    owner: 'Ryan Anggara Deki',
    title: 'Desain Ulang Perpustakaan Digital',
    category: 'UI/UX',
    description:
        'Membuat prototipe antarmuka peminjaman buku yang mudah digunakan.',
    year: '2025',
    icon: Icons.design_services_outlined,
    color: Color(0xFFC46A3A),
  ),
  PortfolioItem(
    owner: 'Nadia Putri',
    title: 'Inovasi Teknologi Lingkungan',
    category: 'Prestasi · Tingkat Provinsi',
    description:
        'Merancang sistem pemantauan lingkungan untuk kompetisi sains pelajar.',
    year: '2025',
    icon: Icons.emoji_events_outlined,
    color: Color(0xFF536B45),
  ),
  PortfolioItem(
    owner: 'Rizky Ramadhan',
    title: 'Peta Cerita Sejarah Lokal',
    category: 'Riset & Data',
    description: 'Mengumpulkan cerita sejarah lokal dan menyajikannya dalam peta interaktif.',
    year: '2025',
    icon: Icons.map_outlined,
    color: Color(0xFF6657A5),
  ),
];

/// Lomba contoh dari berbagai bidang, bukan hanya teknologi.
final sampleCompetitions = [
  Competition(
    id: 'sample-fls2n-tari',
    title: 'FLS2N Tari Kreasi',
    organizer: 'Dinas Pendidikan Kota Bandar Lampung',
    field: 'Seni & Budaya',
    level: CompetitionLevel.city,
    deadline: DateTime(2026, 12, 12),
    description:
        'Festival Lomba Seni Siswa Nasional cabang tari kreasi berkelompok '
        '(3–5 penari). Mengangkat tema budaya daerah Lampung.',
    prize: 'Piala, sertifikat, dan uang pembinaan',
    postedBy: 'Siti Rahmawati',
  ),
  Competition(
    id: 'sample-o2sn-futsal',
    title: 'Turnamen Futsal Antarsekolah',
    organizer: 'KONI Kota Bandar Lampung',
    field: 'Olahraga',
    level: CompetitionLevel.city,
    deadline: DateTime(2027, 1, 8),
    description:
        'Turnamen futsal putra dan putri tingkat SMA. Setiap sekolah '
        'mengirim satu tim berisi 8–12 pemain.',
    prize: 'Trofi dan uang pembinaan Rp5.000.000',
    postedBy: 'Budi Santoso',
  ),
  Competition(
    id: 'sample-lkti',
    title: 'Lomba Karya Tulis Ilmiah Remaja',
    organizer: 'Universitas Lampung',
    field: 'Sains',
    level: CompetitionLevel.province,
    deadline: DateTime(2027, 1, 20),
    description:
        'Tulis gagasan ilmiah untuk masalah lingkungan di sekitar sekolah. '
        'Tim berisi 2–3 siswa dengan satu guru pembimbing.',
    prize: 'Beasiswa dan sertifikat',
    postedBy: 'Budi Santoso',
  ),
  Competition(
    id: 'sample-debat',
    title: 'Lomba Debat Bahasa Indonesia',
    organizer: 'Balai Bahasa Provinsi Lampung',
    field: 'Bahasa & Debat',
    level: CompetitionLevel.province,
    deadline: DateTime(2027, 2, 5),
    description:
        'Debat beregu (3 orang) dengan mosi seputar pendidikan dan teknologi.',
    prize: 'Piala Gubernur',
    postedBy: 'Siti Rahmawati',
  ),
  Competition(
    id: 'sample-inovasi-digital',
    title: 'Lomba Inovasi Digital Pelajar',
    organizer: 'Kementerian Pendidikan',
    field: 'Teknologi',
    level: CompetitionLevel.national,
    deadline: DateTime(2027, 3, 1),
    description:
        'Kembangkan aplikasi atau perangkat yang membantu sekolah. Tim lintas '
        'keahlian: pemrogram, desainer, dan peneliti.',
    prize: 'Total hadiah Rp50.000.000',
    postedBy: 'Budi Santoso',
  ),
];

/// Siswa contoh dari berbagai bidang untuk mode lokal dan pengujian. Pada mode
/// cloud, direktori hanya berisi siswa sungguhan yang sudah membuka aplikasi.
const sampleTalents = [
  TalentProfile(
    name: 'Nadia Putri',
    bio: 'Suka meneliti lingkungan sekitar sekolah dan menari tradisional.',
    skills: ['Riset', 'Tari', 'Koreografi', 'IoT'],
    interests: ['Lingkungan', 'Seni & Pertunjukan'],
    weeklyHours: 5,
  ),
  TalentProfile(
    name: 'Rizky Ramadhan',
    bio: 'Penulis cerpen dan pencinta sejarah lokal Lampung.',
    skills: ['Penulis', 'Riset', 'Public Speaking'],
    interests: ['Sosial & Budaya', 'Bahasa & Debat'],
  ),
  TalentProfile(
    name: 'Siti Aminah',
    bio: 'Senang merancang tampilan aplikasi dan poster acara sekolah.',
    skills: ['UI/UX', 'Desain Grafis', 'Flutter'],
    interests: ['Desain & UI/UX', 'Teknologi'],
    weeklyHours: 5,
  ),
  TalentProfile(
    name: 'Dimas Pratama',
    bio: 'Kapten futsal kelas XI, juga fotografer dokumentasi OSIS.',
    skills: ['Futsal', 'Fotografi', 'Kepemimpinan'],
    interests: ['Olahraga'],
    weeklyHours: 8,
  ),
  TalentProfile(
    name: 'Aulia Rahma',
    bio: 'Anggota klub debat bahasa Inggris, suka berbicara di depan umum.',
    skills: ['Debat', 'Bahasa Inggris', 'Public Speaking'],
    interests: ['Bahasa & Debat', 'Pendidikan'],
    openToInvite: false,
  ),
];

/// Pesan contoh agar ruang diskusi proyek contoh tidak kosong.
final sampleTeamMessages = [
  TeamMessage(
    id: 'sample-msg-1',
    projectId: 'sample-water-iot',
    sender: 'Nadia Putri',
    text: 'Halo tim! Minggu ini kita fokus menentukan titik pengukuran air ya.',
    sentAt: DateTime(2026, 11, 20, 15, 30),
  ),
  TeamMessage(
    id: 'sample-msg-2',
    projectId: 'sample-water-iot',
    sender: 'Rizky Ramadhan',
    text: 'Siap. Aku cek sumur dekat kantin dan kolam belakang sekolah.',
    sentAt: DateTime(2026, 11, 20, 15, 42),
  ),
];

/// Profil siswa contoh (dulu tertulis langsung di aplikasi).
const ryanProfile = ProfileDetails(
  bio:
      'Siswa yang tertarik pada pengembangan aplikasi mobile, desain produk '
      'digital, dan kolaborasi lintas keahlian.',
  institution: 'SMA Nusantara · Bandar Lampung',
  skills: ['Flutter', 'UI/UX', 'Prototyping', 'Kolaborasi'],
  interests: ['Teknologi', 'Desain & UI/UX', 'Lingkungan'],
);

/// Akun demo mode lokal: siswa pertama dipakai bila belum ada siswa terdaftar.
const sampleAccounts = [
  UserAccount(
    name: 'Ryan Anggara Deki',
    role: UserRole.student,
    email: 'ryan@school.id',
    details: ryanProfile,
  ),
  UserAccount(
    name: 'Budi Santoso',
    role: UserRole.teacher,
    email: 'budi.santoso@school.id',
    details: ProfileDetails(
      bio: 'Mendampingi siswa mengembangkan ide menjadi proyek yang berdampak.',
      institution: 'SMA Nusantara · Bandar Lampung',
      skills: ['Mentoring', 'IoT', 'Riset'],
    ),
  ),
  UserAccount(
    name: 'Siti Rahmawati',
    role: UserRole.teacher,
    email: 'siti.rahmawati@school.id',
  ),
];

/// Guru contoh untuk pilihan guru pendamping.
const sampleTeachers = ['Budi Santoso', 'Siti Rahmawati'];

/// Seluruh data contoh, dipasang ke aplikasi lewat `ProjectNexusApp(seed:)`.
final sampleSeed = SeedData(
  projects: sampleProjects,
  applications: sampleApplications,
  workspaceTasks: sampleWorkspaceTasks,
  portfolioItems: samplePortfolioItems,
  competitions: sampleCompetitions,
  talents: sampleTalents,
  messages: sampleTeamMessages,
  accounts: sampleAccounts,
);

/// Mengisi server tiruan dengan data contoh, seperti Firestore yang sudah
/// berisi data. Aplikasi tidak lagi mengunggah data contoh sendiri.
Future<void> seedServer(MemoryCloudStore cloud) async {
  for (final project in sampleProjects) {
    await cloud.set('projects', project.id, project.toJson());
  }
  for (final application in sampleApplications) {
    await cloud.set('applications', application.id, application.toJson());
  }
  for (final item in samplePortfolioItems) {
    final id = PortfolioItem.idFor(item.owner, item.title);
    await cloud.set('portfolio_items', id, item.copyWith(id: id).toJson());
  }
  for (final entry in sampleWorkspaceTasks.entries) {
    await cloud.set('workspaces', entry.key, {
      'projectId': entry.key,
      'tasks': [for (final task in entry.value) task.toJson()],
    });
  }
}
