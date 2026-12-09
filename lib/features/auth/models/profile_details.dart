/// Isi profil yang diisi pengguna sendiri: bio, institusi, keahlian, minat,
/// dan waktu luang. Disimpan bersama akunnya (koleksi `users` pada mode
/// cloud) sehingga sama di semua perangkat.
class ProfileDetails {
  const ProfileDetails({
    this.bio = '',
    this.institution = '',
    this.skills = const [],
    this.interests = const [],
    this.weeklyHours = 3,
  });

  final String bio;
  final String institution;
  final List<String> skills;
  final List<String> interests;
  final int weeklyHours;

  /// Profil yang belum pernah diisi.
  bool get isEmpty =>
      bio.trim().isEmpty &&
      institution.trim().isEmpty &&
      skills.isEmpty &&
      interests.isEmpty;

  Map<String, dynamic> toJson() => {
    'bio': bio,
    'institution': institution,
    'skills': skills,
    'interests': interests,
    'weeklyHours': weeklyHours,
  };

  /// Membaca profil; kolom yang hilang atau rusak diganti nilai kosong.
  static ProfileDetails fromJson(Object? json) {
    if (json is! Map) return const ProfileDetails();
    List<String> strings(Object? value) => [
      if (value is List)
        for (final item in value)
          if (item is String) item,
    ];
    return ProfileDetails(
      bio: json['bio'] is String ? json['bio'] as String : '',
      institution: json['institution'] is String
          ? json['institution'] as String
          : '',
      skills: strings(json['skills']),
      interests: strings(json['interests']),
      weeklyHours: json['weeklyHours'] is int ? json['weeklyHours'] as int : 3,
    );
  }
}
