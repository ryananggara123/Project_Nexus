import '../../features/auth/data/account_service.dart';
import '../../features/competitions/models/competition.dart';
import '../../features/dashboard/models/dashboard_models.dart';
import '../../features/dashboard/models/portfolio_item.dart';
import '../../features/dashboard/models/project_application.dart';
import '../../features/dashboard/models/workspace_task.dart';
import '../../features/discussion/models/team_message.dart';
import '../../features/talent/models/talent_profile.dart';

/// Data awal untuk penyimpanan yang belum pernah menyimpan apa pun ke
/// database lokal. Aplikasi sendiri memakai [SeedData.empty], sehingga semua
/// data berasal dari database; pengujian dapat mengisinya dengan data contoh.
class SeedData {
  const SeedData({
    this.projects = const [],
    this.applications = const [],
    this.workspaceTasks = const {},
    this.portfolioItems = const [],
    this.competitions = const [],
    this.talents = const [],
    this.messages = const [],
    this.accounts = const [],
  });

  static const empty = SeedData();

  final List<ProjectListing> projects;
  final List<ProjectApplication> applications;
  final Map<String, List<WorkspaceTask>> workspaceTasks;
  final List<PortfolioItem> portfolioItems;
  final List<Competition> competitions;
  final List<TalentProfile> talents;
  final List<TeamMessage> messages;

  /// Akun demo untuk mode lokal pada pengujian (siswa dan guru).
  final List<UserAccount> accounts;
}
