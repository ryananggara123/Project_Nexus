import 'package:flutter/material.dart';

/// Halaman yang dibuka saat tombol sebuah langkah ditekan.
enum StartTarget { profile, feed, workspace, portfolio }

/// Satu langkah memulai bagi siswa baru. Status selesai dihitung dari data
/// aplikasi yang sudah ada, sehingga tidak perlu disimpan terpisah.
class StartStep {
  const StartStep({
    required this.id,
    required this.title,
    required this.hint,
    required this.action,
    required this.icon,
    required this.target,
    required this.done,
  });

  final String id;
  final String title;
  final String hint;

  /// Label tombol yang membuka halaman terkait, misalnya "Buka Profil".
  final String action;
  final IconData icon;
  final StartTarget target;
  final bool done;
}

/// Fakta tentang aktivitas siswa yang dipakai untuk menilai langkah.
class StartFacts {
  const StartFacts({
    this.profileComplete = false,
    this.hasPhoto = false,
    this.appliedOrSubmitted = false,
    this.joinedTeam = false,
    this.finishedTask = false,
    this.addedWork = false,
  });

  final bool profileComplete;
  final bool hasPhoto;
  final bool appliedOrSubmitted;
  final bool joinedTeam;
  final bool finishedTask;
  final bool addedWork;
}

class StartProgress {
  const StartProgress(this.steps);

  final List<StartStep> steps;

  int get completed => steps.where((step) => step.done).length;
  bool get isComplete => completed == steps.length;
  double get fraction => steps.isEmpty ? 1 : completed / steps.length;

  /// Langkah pertama yang belum selesai.
  StartStep? get next {
    for (final step in steps) {
      if (!step.done) return step;
    }
    return null;
  }
}

/// Langkah memulai, berurutan dari yang paling dasar.
StartProgress startStepsFor(StartFacts facts) => StartProgress([
  StartStep(
    id: 'profile',
    title: 'Lengkapi profil',
    hint: 'Tulis bio singkat dan pilih minimal tiga keahlian.',
    action: 'Buka Profil',
    icon: Icons.badge_outlined,
    target: StartTarget.profile,
    done: facts.profileComplete,
  ),
  StartStep(
    id: 'photo',
    title: 'Pasang foto profil',
    hint: 'Foto memudahkan ketua tim dan guru mengenalimu.',
    action: 'Buka Profil',
    icon: Icons.photo_camera_outlined,
    target: StartTarget.profile,
    done: facts.hasPhoto,
  ),
  StartStep(
    id: 'project',
    title: 'Lamar atau ajukan proyek',
    hint: 'Pilih proyek yang sesuai di Beranda, atau ajukan idemu ke guru.',
    action: 'Lihat proyek',
    icon: Icons.send_outlined,
    target: StartTarget.feed,
    done: facts.appliedOrSubmitted,
  ),
  StartStep(
    id: 'team',
    title: 'Bergabung dalam tim',
    hint: 'Lamaranmu diterima ketua tim atau proyekmu disetujui guru.',
    action: 'Lihat proyek',
    icon: Icons.groups_2_outlined,
    target: StartTarget.feed,
    done: facts.joinedTeam,
  ),
  StartStep(
    id: 'task',
    title: 'Selesaikan tugas pertama',
    hint: 'Tandai tugasmu sebagai selesai di Workspace.',
    action: 'Buka Workspace',
    icon: Icons.task_alt_rounded,
    target: StartTarget.workspace,
    done: facts.finishedTask,
  ),
  StartStep(
    id: 'work',
    title: 'Tambahkan karya ke portofolio',
    hint: 'Dokumentasikan hasil kerjamu beserta fotonya.',
    action: 'Buka Portofolio',
    icon: Icons.collections_outlined,
    target: StartTarget.portfolio,
    done: facts.addedWork,
  ),
]);
