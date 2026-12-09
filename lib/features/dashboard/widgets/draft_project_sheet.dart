import 'package:flutter/material.dart';

import '../../../core/theme/project_nexus_colors.dart';
import '../../competitions/models/competition.dart';
import '../models/dashboard_models.dart';
import 'skill_picker.dart';

class DraftProjectSheet extends StatefulWidget {
  const DraftProjectSheet({
    required this.studentName,
    this.teachers = const [],
    this.projectToRevise,
    this.competition,
    super.key,
  });

  /// Nama guru terdaftar (dari database) yang dapat dipilih sebagai pendamping.
  final List<String> teachers;

  /// Lomba dari Papan Info Lomba; nama lomba terisi otomatis dan proyek
  /// ditautkan ke lomba tersebut.
  final Competition? competition;

  final String studentName;
  final ProjectListing? projectToRevise;

  @override
  State<DraftProjectSheet> createState() => _DraftProjectSheetState();
}

class _DraftProjectSheetState extends State<DraftProjectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _firstStepController = TextEditingController();
  final _eventController = TextEditingController();
  final Set<String> _selectedSkills = {};
  late String? _selectedTeacher;
  ProjectDifficulty _selectedDifficulty = ProjectDifficulty.beginner;
  int _weeklyHours = 3;

  @override
  void initState() {
    super.initState();
    final project = widget.projectToRevise;
    _titleController.text = project?.title ?? '';
    _descriptionController.text = project?.description ?? '';
    _firstStepController.text = project?.firstStep ?? '';
    _eventController.text = widget.competition?.title ?? '';
    _selectedTeacher = project?.teacherName;
    _selectedDifficulty = project?.difficulty ?? ProjectDifficulty.beginner;
    _weeklyHours = project?.weeklyHours ?? 3;
    _selectedSkills.addAll(project?.skills ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _firstStepController.dispose();
    _eventController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projectToRevise = widget.projectToRevise;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Container(
            decoration: const BoxDecoration(
              color: ProjectNexusColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 5,
                          decoration: BoxDecoration(
                            color: ProjectNexusColors.border,
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        projectToRevise == null
                            ? 'PENGAJUAN PROYEK'
                            : 'REVISI PENGAJUAN',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: ProjectNexusColors.teal,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        projectToRevise == null
                            ? 'Ceritakan ide proyekmu'
                            : 'Sempurnakan idemu',
                        style: const TextStyle(
                          color: ProjectNexusColors.ink,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        projectToRevise == null
                            ? 'Ceritakan idemu dan buat langkah awal yang terasa mudah untuk calon anggota.'
                            : 'Perbarui detail proyek berdasarkan masukan guru, lalu kirim kembali untuk ditinjau.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: ProjectNexusColors.muted,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: ProjectNexusColors.mint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: ProjectNexusColors.teal,
                              size: 19,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                projectToRevise == null
                                    ? 'Pengajuan akan ditampilkan di feed setelah disetujui guru pendamping.'
                                    : 'Revisi dikirim kepada ${projectToRevise.teacherName}. Guru pendamping tidak dapat diubah.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: ProjectNexusColors.ink,
                                      height: 1.45,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      TextFormField(
                        key: const Key('draft_project_title'),
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Judul proyek atau lomba',
                          hintText: 'Contoh: Tari Kreasi Nusantara',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Judul proyek wajib diisi.'
                            : null,
                      ),
                      if (projectToRevise == null) ...[
                        const SizedBox(height: 13),
                        TextFormField(
                          key: const Key('draft_project_event'),
                          controller: _eventController,
                          decoration: const InputDecoration(
                            labelText: 'Nama lomba atau kegiatan (opsional)',
                            hintText: 'Contoh: FLS2N Tingkat Kota',
                          ),
                        ),
                      ],
                      const SizedBox(height: 13),
                      TextFormField(
                        key: const Key('draft_project_description'),
                        controller: _descriptionController,
                        minLines: 3,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi dan target',
                          hintText: 'Jelaskan masalah, ide solusi, dan target proyek.',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Deskripsi proyek wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 13),
                      DropdownButtonFormField<ProjectDifficulty>(
                        key: const Key('draft_project_difficulty'),
                        initialValue: _selectedDifficulty,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Tingkat pengalaman proyek',
                          helperMaxLines: 2,
                          helperText: 'Pilih pemula bila anggota baru juga bisa belajar sambil berkontribusi.',
                        ),
                        items: ProjectDifficulty.values
                            .map(
                              (difficulty) => DropdownMenuItem(
                                value: difficulty,
                                child: Text(difficulty.label),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedDifficulty = value);
                          }
                        },
                      ),
                      const SizedBox(height: 13),
                      DropdownButtonFormField<int>(
                        key: const Key('draft_project_weekly_hours'),
                        initialValue: _weeklyHours,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Perkiraan waktu per anggota',
                          helperMaxLines: 2,
                          helperText:
                              'Jam per minggu, sesuaikan dengan beban sekolah.',
                        ),
                        items: const [1, 2, 3, 5, 8]
                            .map(
                              (hours) => DropdownMenuItem(
                                value: hours,
                                child: Text('$hours jam per minggu'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _weeklyHours = value);
                          }
                        },
                      ),
                      const SizedBox(height: 13),
                      TextFormField(
                        key: const Key('draft_project_first_step'),
                        controller: _firstStepController,
                        minLines: 2,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Langkah pertama yang ringan',
                          hintText: 'Contoh: wawancarai satu teman tentang masalah ini.',
                          alignLabelWithHint: true,
                          helperMaxLines: 2,
                          helperText: 'Bantu calon anggota tahu bahwa mereka bisa mulai dari hal kecil.',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Tuliskan langkah pertama untuk memulai proyek.'
                            : null,
                      ),
                      const SizedBox(height: 13),
                      FormField<Set<String>>(
                        initialValue: _selectedSkills,
                        validator: (value) => value == null || value.isEmpty
                            ? 'Pilih minimal satu keahlian yang dibutuhkan.'
                            : null,
                        builder: (field) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Keahlian yang dibutuhkan',
                              style: TextStyle(
                                color: ProjectNexusColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Tidak semua anggota harus sudah menguasai semuanya; keterampilan bisa dipelajari bersama.',
                              style: TextStyle(
                                color: ProjectNexusColors.muted,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SkillPicker(
                              keyPrefix: 'draft_skill_',
                              selected: _selectedSkills,
                              onChanged: (skills) {
                                setState(() {
                                  _selectedSkills
                                    ..clear()
                                    ..addAll(skills);
                                });
                                field.didChange(Set.of(_selectedSkills));
                              },
                            ),
                            if (field.errorText != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 12,
                                  top: 5,
                                ),
                                child: Text(
                                  field.errorText!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 13),
                      DropdownButtonFormField<String>(
                        key: const Key('draft_project_teacher'),
                        initialValue: _selectedTeacher,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Guru pendamping',
                          helperMaxLines: 2,
                          helperText: projectToRevise != null
                              ? 'Tetap ditinjau oleh guru yang sama.'
                              : widget.teachers.isEmpty
                              ? 'Belum ada guru terdaftar. Hubungi admin sekolah.'
                              : 'Pilih guru yang akan meninjau pengajuan.',
                        ),
                        items: [
                          if (projectToRevise == null)
                            for (final teacher in widget.teachers)
                              if (teacher != _selectedTeacher)
                                DropdownMenuItem(
                                  value: teacher,
                                  child: Text(teacher),
                                ),
                          if (_selectedTeacher != null)
                            DropdownMenuItem(
                              value: _selectedTeacher,
                              child: Text(_selectedTeacher!),
                            ),
                        ],
                        onChanged: projectToRevise == null
                            ? (value) =>
                                  setState(() => _selectedTeacher = value)
                            : null,
                        validator: (value) =>
                            value == null ? 'Pilih guru pendamping.' : null,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const Key('draft_project_submit'),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              final previous = widget.projectToRevise;
                              Navigator.pop(
                                context,
                                previous == null
                                    ? ProjectListing(
                                        id: 'project-${DateTime.now().microsecondsSinceEpoch}',
                                        title: _titleController.text.trim(),
                                        leader: widget.studentName,
                                        event:
                                            _eventController.text.trim().isEmpty
                                            ? 'Proyek siswa'
                                            : _eventController.text.trim(),
                                        description: _descriptionController.text
                                            .trim(),
                                        skills: _selectedSkills.toList(),
                                        teacherName: _selectedTeacher!,
                                        statusAcc: 'pending',
                                        recruitmentOpen: false,
                                        difficulty: _selectedDifficulty,
                                        weeklyHours: _weeklyHours,
                                        firstStep: _firstStepController.text
                                            .trim(),
                                        competitionId: widget.competition?.id,
                                      )
                                    : previous.copyWith(
                                        title: _titleController.text.trim(),
                                        description: _descriptionController.text
                                            .trim(),
                                        difficulty: _selectedDifficulty,
                                        weeklyHours: _weeklyHours,
                                        firstStep: _firstStepController.text
                                            .trim(),
                                        statusAcc: 'pending',
                                        clearReviewNote: true,
                                      ),
                              );
                            }
                          },
                          icon: Icon(
                            projectToRevise == null
                                ? Icons.send_rounded
                                : Icons.replay_rounded,
                          ),
                          label: Text(
                            widget.projectToRevise == null
                                ? 'Kirim untuk ditinjau'
                                : 'Kirim ulang untuk ditinjau',
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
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
}
