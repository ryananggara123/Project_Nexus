enum ProjectDifficulty {
  beginner('Pemula'),
  intermediate('Menengah'),
  advanced('Lanjutan');

  const ProjectDifficulty(this.label);

  final String label;
}

/// Hasil lomba yang dicatat ketua tim setelah lomba selesai.
enum CompetitionResult {
  champion1('Juara 1'),
  champion2('Juara 2'),
  champion3('Juara 3'),
  honorable('Juara Harapan'),
  finalist('Finalis'),
  participant('Peserta');

  const CompetitionResult(this.label);

  final String label;

  bool get isWinner =>
      this == champion1 || this == champion2 || this == champion3;
}

/// Status hasil lomba: diajukan ketua, lalu diverifikasi guru pendamping.
enum ResultStatus {
  pending('Menunggu verifikasi guru'),
  verified('Terverifikasi'),
  rejected('Perlu diperbaiki');

  const ResultStatus(this.label);

  final String label;
}

class ProjectListing {
  const ProjectListing({
    required this.id,
    required this.title,
    required this.leader,
    required this.event,
    required this.description,
    required this.skills,
    required this.teacherName,
    required this.statusAcc,
    required this.recruitmentOpen,
    this.difficulty = ProjectDifficulty.beginner,
    this.weeklyHours = 3,
    this.firstStep = '',
    this.reviewNote,
    this.competitionId,
    this.result,
    this.resultNote,
    this.resultAt,
    this.resultStatus,
    this.resultProofId,
    this.resultReviewNote,
  });

  final String id;
  final String title;
  final String leader;
  final String event;
  final String description;
  final List<String> skills;
  final String teacherName;
  final String statusAcc;
  final bool recruitmentOpen;
  final ProjectDifficulty difficulty;
  final int weeklyHours;
  final String firstStep;
  final String? reviewNote;

  /// Lomba di Papan Info Lomba yang diikuti tim ini, bila ada.
  final String? competitionId;

  final CompetitionResult? result;
  final String? resultNote;
  final DateTime? resultAt;

  /// Status verifikasi hasil oleh guru pendamping; `null` bila belum ada hasil.
  final ResultStatus? resultStatus;

  /// ID foto sertifikat resmi yang diunggah ketua sebagai bukti.
  final String? resultProofId;

  /// Catatan guru saat menolak hasil.
  final String? resultReviewNote;

  /// Hasil yang sudah diverifikasi guru dan boleh tampil sebagai prestasi.
  bool get hasVerifiedResult =>
      result != null && resultStatus == ResultStatus.verified;

  ProjectListing copyWith({
    String? title,
    String? description,
    String? statusAcc,
    bool? recruitmentOpen,
    ProjectDifficulty? difficulty,
    int? weeklyHours,
    String? firstStep,
    String? reviewNote,
    bool clearReviewNote = false,
    CompetitionResult? result,
    String? resultNote,
    DateTime? resultAt,
    ResultStatus? resultStatus,
    String? resultProofId,
    String? resultReviewNote,
    bool clearResultReviewNote = false,
  }) {
    return ProjectListing(
      id: id,
      title: title ?? this.title,
      leader: leader,
      event: event,
      description: description ?? this.description,
      skills: skills,
      teacherName: teacherName,
      statusAcc: statusAcc ?? this.statusAcc,
      recruitmentOpen: recruitmentOpen ?? this.recruitmentOpen,
      difficulty: difficulty ?? this.difficulty,
      weeklyHours: weeklyHours ?? this.weeklyHours,
      firstStep: firstStep ?? this.firstStep,
      reviewNote: clearReviewNote ? null : reviewNote ?? this.reviewNote,
      competitionId: competitionId,
      result: result ?? this.result,
      resultNote: resultNote ?? this.resultNote,
      resultAt: resultAt ?? this.resultAt,
      resultStatus: resultStatus ?? this.resultStatus,
      resultProofId: resultProofId ?? this.resultProofId,
      resultReviewNote: clearResultReviewNote
          ? null
          : resultReviewNote ?? this.resultReviewNote,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'leader': leader,
    'event': event,
    'description': description,
    'skills': skills,
    'teacherName': teacherName,
    'statusAcc': statusAcc,
    'recruitmentOpen': recruitmentOpen,
    'difficulty': difficulty.name,
    'weeklyHours': weeklyHours,
    'firstStep': firstStep,
    'reviewNote': reviewNote,
    'competitionId': competitionId,
    'result': result?.name,
    'resultNote': resultNote,
    'resultAt': resultAt?.millisecondsSinceEpoch,
    'resultStatus': resultStatus?.name,
    'resultProofId': resultProofId,
    'resultReviewNote': resultReviewNote,
  };

  /// Membaca proyek dari database; `null` bila datanya tidak lengkap atau rusak.
  static ProjectListing? tryFromJson(Map<String, dynamic> json) {
    try {
      return ProjectListing(
        id: json['id'] as String,
        title: json['title'] as String,
        leader: json['leader'] as String,
        event: json['event'] as String,
        description: json['description'] as String,
        skills: List<String>.unmodifiable(json['skills'] as List),
        teacherName: json['teacherName'] as String,
        statusAcc: json['statusAcc'] as String,
        recruitmentOpen: json['recruitmentOpen'] as bool,
        difficulty: ProjectDifficulty.values.byName(
          json['difficulty'] as String,
        ),
        weeklyHours: json['weeklyHours'] as int,
        firstStep: json['firstStep'] as String,
        reviewNote: json['reviewNote'] as String?,
        competitionId: json['competitionId'] as String?,
        result: switch (json['result']) {
          final String name => CompetitionResult.values.byName(name),
          _ => null,
        },
        resultNote: json['resultNote'] as String?,
        resultAt: switch (json['resultAt']) {
          final int millis => DateTime.fromMillisecondsSinceEpoch(millis),
          _ => null,
        },
        // Hasil lama yang dicatat sebelum ada verifikasi dianggap menunggu.
        resultStatus: switch (json['resultStatus']) {
          final String name => ResultStatus.values.byName(name),
          _ when json['result'] != null => ResultStatus.pending,
          _ => null,
        },
        resultProofId: json['resultProofId'] as String?,
        resultReviewNote: json['resultReviewNote'] as String?,
      );
    } on TypeError {
      return null;
    } on ArgumentError {
      return null;
    }
  }
}
