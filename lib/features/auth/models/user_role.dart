enum UserRole { student, teacher, admin }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.student => 'Siswa',
    UserRole.teacher => 'Guru Pendamping',
    UserRole.admin => 'Admin Sekolah',
  };
}
