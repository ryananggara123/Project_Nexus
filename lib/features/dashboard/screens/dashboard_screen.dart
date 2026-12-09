import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/project_nexus_colors.dart';
import '../../auth/models/user_role.dart';
import '../../auth/widgets/auth_widgets.dart';
import '../../competitions/models/competition.dart';
import '../../competitions/models/competition_store.dart';
import '../../competitions/models/result_proof_store.dart';
import '../../../core/media/photo_picker.dart';

import 'dart:typed_data';

import '../../competitions/screens/competitions_screen.dart';
import '../../discussion/models/team_chat_store.dart';
import '../../discussion/screens/team_discussion_screen.dart';
import '../../competitions/certificate.dart';
import '../../getting_started/getting_started.dart';
import '../../getting_started/getting_started_card.dart';
import '../../notifications/data/system_notifier.dart';
import '../../notifications/models/app_notification.dart';
import '../../notifications/models/notification_store.dart';
import '../../notifications/widgets/notification_center.dart';
import '../../auth/models/profile_details.dart';
import '../data/recommendation_preferences_store.dart';
import '../models/dashboard_models.dart';
import '../models/project_application.dart';
import '../models/portfolio_item.dart';
import '../models/project_recommender.dart';
import '../models/project_workflow_store.dart';
import '../models/team_work_store.dart';
import '../models/profile_data.dart';
import '../models/profile_photo_store.dart';
import '../models/workspace_task.dart';
import '../widgets/approval_request_card.dart';
import '../widgets/applicant_management_dialog.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_tab_bar.dart';
import '../widgets/draft_project_sheet.dart';
import '../widgets/project_card.dart';
import '../widgets/skill_filter_list.dart';
import 'portfolio_screen.dart';
import 'profile_screen.dart';
import 'workspace_screen.dart';
import '../../talent/models/talent_profile.dart';
import '../../talent/models/talent_store.dart';
import '../../talent/screens/talent_directory_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.role,
    required this.onLogout,
    required this.projectStore,
    this.teamStore,
    this.notificationStore,
    this.competitionStore,
    this.talentStore,
    this.chatStore,
    this.proofStore,
    this.studentName,
    this.teacherName,
    this.email,
    this.profileDetails = const ProfileDetails(),
    this.onProfileSaved,
    this.teachers = const [],
    super.key,
  });

  /// Isi profil dari akun (database). Kosong untuk pengguna baru.
  final ProfileDetails profileDetails;

  /// Menyimpan perubahan profil ke database akun.
  final ValueChanged<ProfileDetails>? onProfileSaved;

  /// Guru terdaftar untuk pilihan guru pendamping.
  final List<String> teachers;

  final UserRole role;
  final VoidCallback onLogout;
  final ProjectWorkflowStore projectStore;

  /// Penyimpanan tugas Workspace dan portofolio. Bila kosong, layar membuat
  /// penyimpanan sendiri di memori.
  final TeamWorkStore? teamStore;

  /// Pusat notifikasi. Bila kosong, layar membuat penyimpanan sendiri di memori.
  final NotificationStore? notificationStore;

  /// Papan Info Lomba. Bila kosong, layar membuat penyimpanan sendiri.
  final CompetitionStore? competitionStore;

  /// Direktori Siswa. Bila kosong, layar membuat penyimpanan sendiri.
  final TalentStore? talentStore;

  /// Ruang diskusi tim. Bila kosong, layar membuat penyimpanan sendiri.
  final TeamChatStore? chatStore;

  /// Foto sertifikat resmi sebagai bukti hasil lomba.
  final ResultProofStore? proofStore;
  final String? studentName;
  final String? teacherName;

  /// Email akun yang masuk, ditampilkan di profil.
  final String? email;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  /// Hanya dipakai untuk memindahkan profil lama yang dulu disimpan di
  /// perangkat ke database akun.
  static const _legacyPreferences = RecommendationPreferencesStore();

  int _navigationIndex = 0;
  int _dashboardTab = 0;
  String? _selectedWorkspaceProjectId;
  String _selectedSkill = 'Semua';
  String _searchQuery = '';
  bool _beginnerOnly = false;
  bool _profileEdited = false;
  TeamWorkStore? _ownedTeamStore;
  late final TeamWorkStore _teamStore =
      widget.teamStore ?? (_ownedTeamStore = TeamWorkStore());
  NotificationStore? _ownedNotificationStore;
  late final NotificationStore _notifications =
      widget.notificationStore ??
      (_ownedNotificationStore = NotificationStore());
  StreamSubscription<AppNotification>? _incomingNotifications;
  CompetitionStore? _ownedCompetitionStore;
  late final CompetitionStore _competitions =
      widget.competitionStore ?? (_ownedCompetitionStore = CompetitionStore());
  TalentStore? _ownedTalentStore;
  late final TalentStore _talents =
      widget.talentStore ?? (_ownedTalentStore = TalentStore());
  TeamChatStore? _ownedChatStore;
  late final TeamChatStore _chat =
      widget.chatStore ?? (_ownedChatStore = TeamChatStore());
  ResultProofStore? _ownedProofStore;
  late final ResultProofStore _proofs =
      widget.proofStore ?? (_ownedProofStore = ResultProofStore());

  /// Profil disusun dari akun yang masuk; isinya berasal dari database.
  late ProfileData _profile = ProfileData(
    name: _isTeacherView ? _currentTeacherName : widget.studentName ?? '',
    roleLabel: _isTeacherView ? 'Guru Pendamping' : 'Siswa',
    email: widget.email ?? '',
    institution: widget.profileDetails.institution,
    bio: widget.profileDetails.bio,
    skills: widget.profileDetails.skills,
    interests: widget.profileDetails.interests,
    weeklyAvailableHours: widget.profileDetails.weeklyHours,
  );

  bool get _isTeacherView => widget.role == UserRole.teacher;
  String get _currentTeacherName => widget.teacherName ?? '';
  List<ProjectListing> get _projects => widget.projectStore.projects;

  List<ProjectRecommendation> get _visibleProjects {
    final filteredProjects = _projects.where((project) {
      final matchesSkill =
          _selectedSkill == 'Semua' || project.skills.contains(_selectedSkill);
      final searchText =
          '${project.title} ${project.leader} ${project.event} ${project.skills.join(' ')}'
              .toLowerCase();
      return project.statusAcc == 'approved' &&
          project.recruitmentOpen &&
          (!_beginnerOnly ||
              project.difficulty == ProjectDifficulty.beginner) &&
          matchesSkill &&
          searchText.contains(_searchQuery.toLowerCase());
    });
    return ProjectRecommender.rank(
      projects: filteredProjects,
      profile: _profile,
    );
  }

  @override
  void initState() {
    super.initState();
    widget.projectStore.addListener(_onStoreChanged);
    _teamStore.addListener(_onStoreChanged);
    _talents.addListener(_onStoreChanged);
    _watchWorkspaces();
    _chat.addListener(_onStoreChanged);
    _proofs.addListener(_onStoreChanged);
    _incomingNotifications = _notifications.incoming.listen(_announce);
    if (!_isTeacherView) unawaited(_migrateLegacyProfile());
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectStore != widget.projectStore) {
      oldWidget.projectStore.removeListener(_onStoreChanged);
      widget.projectStore.addListener(_onStoreChanged);
    }
  }

  @override
  void dispose() {
    widget.projectStore.removeListener(_onStoreChanged);
    _teamStore.removeListener(_onStoreChanged);
    _talents.removeListener(_onStoreChanged);
    _chat.removeListener(_onStoreChanged);
    _proofs.removeListener(_onStoreChanged);
    _ownedProofStore?.dispose();
    _ownedTeamStore?.dispose();
    _ownedTalentStore?.dispose();
    _ownedChatStore?.dispose();
    unawaited(_incomingNotifications?.cancel());
    _ownedNotificationStore?.dispose();
    _ownedCompetitionStore?.dispose();
    super.dispose();
  }

  /// Nama penerima notifikasi untuk akun yang sedang masuk.
  String get _notificationRecipient =>
      _isTeacherView ? _currentTeacherName : _profile.name;

  Widget get _notificationBell => NotificationBell(
    store: _notifications,
    recipient: _notificationRecipient,
  );

  /// Notifikasi yang tiba dari perangkat lain langsung diumumkan: di bilah
  /// notifikasi perangkat bila aplikasi sedang di latar belakang, atau sebagai
  /// pesan singkat bila aplikasi sedang dibuka.
  void _announce(AppNotification notification) {
    if (!mounted ||
        notification.recipient.toLowerCase() !=
            _notificationRecipient.toLowerCase()) {
      return;
    }
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) {
      unawaited(SystemNotifier.instance.show(notification));
      return;
    }
    _showMessage(
      SnackBar(
        content: Row(
          children: [
            Icon(notification.type.icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text('${notification.title} · ${notification.body}'),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'Lihat',
          onPressed: () => showNotificationCenter(
            context,
            store: _notifications,
            recipient: _notificationRecipient,
          ),
        ),
      ),
    );
  }

  void _onStoreChanged() {
    _watchWorkspaces();
    if (mounted) setState(() {});
  }

  /// Papan tugas hanya diambil untuk proyek yang boleh dibuka pengguna,
  /// sesuai aturan keamanan server.
  void _watchWorkspaces() {
    for (final project in _workspaceProjects) {
      _teamStore.watchWorkspace(project.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideLayout = constraints.maxWidth >= 1000;
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (isWideLayout) ...[
                  _buildSideNavigation(),
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: ProjectNexusColors.border,
                  ),
                ],
                Expanded(child: _buildCurrentPage()),
              ],
            ),
          ),
          floatingActionButton: !_isTeacherView && _navigationIndex == 0
              ? FloatingActionButton.extended(
                  onPressed: _openDraftForm,
                  icon: const Icon(Icons.add),
                  label: const Text('Ajukan proyek'),
                )
              : null,
          bottomNavigationBar: isWideLayout ? null : _buildBottomNavigation(),
        );
      },
    );
  }

  Widget _buildCurrentPage() {
    if (_navigationIndex == 0) {
      return _isTeacherView ? _buildTeacherQueue() : _buildDashboard();
    }
    if (_navigationIndex == 1) return _buildCompetitions();
    if (_navigationIndex == 2) return _buildWorkspace();
    if (_navigationIndex == 3) return _buildPortfolio();
    return _buildProfile();
  }

  Widget _buildSideNavigation() {
    return Container(
      width: 248,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 0, 28),
            child: Row(
              children: [
                const Expanded(child: BrandMark(size: 36)),
                _notificationBell,
              ],
            ),
          ),
          Expanded(
            child: NavigationRail(
              extended: true,
              minExtendedWidth: 212,
              backgroundColor: Colors.transparent,
              selectedIndex: _navigationIndex,
              onDestinationSelected: (index) {
                setState(() => _navigationIndex = index);
              },
              useIndicator: true,
              indicatorColor: ProjectNexusColors.mint,
              selectedIconTheme: const IconThemeData(
                color: ProjectNexusColors.teal,
              ),
              selectedLabelTextStyle: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(
                    color: ProjectNexusColors.ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
              unselectedIconTheme: const IconThemeData(
                color: ProjectNexusColors.muted,
              ),
              unselectedLabelTextStyle: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(
                    color: ProjectNexusColors.muted,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Beranda'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.emoji_events_outlined),
                  selectedIcon: Icon(Icons.emoji_events_rounded),
                  label: Text('Lomba'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.view_kanban_outlined),
                  selectedIcon: Icon(Icons.view_kanban_rounded),
                  label: Text('Workspace'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.collections_bookmark_outlined),
                  selectedIcon: Icon(Icons.collections_bookmark_rounded),
                  label: Text('Portofolio'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Profil'),
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: PersonAvatar(_profile.name),
            title: Text(
              _profile.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ProjectNexusColors.ink,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              _isTeacherView ? 'Guru pendamping' : 'Siswa',
              style: const TextStyle(
                color: ProjectNexusColors.muted,
                fontSize: 12,
              ),
            ),
            trailing: IconButton(
              tooltip: 'Keluar',
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded, size: 19),
              color: ProjectNexusColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: ProjectNexusColors.border)),
      ),
      child: NavigationBar(
        selectedIndex: _navigationIndex,
        onDestinationSelected: (index) {
          setState(() => _navigationIndex = index);
        },
        destinations: _navigationDestinations,
      ),
    );
  }

  static const _navigationDestinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Beranda',
    ),
    NavigationDestination(
      icon: Icon(Icons.emoji_events_outlined),
      selectedIcon: Icon(Icons.emoji_events_rounded),
      label: 'Lomba',
    ),
    NavigationDestination(
      icon: Icon(Icons.view_kanban_outlined),
      selectedIcon: Icon(Icons.view_kanban_rounded),
      label: 'Workspace',
    ),
    NavigationDestination(
      icon: Icon(Icons.collections_bookmark_outlined),
      selectedIcon: Icon(Icons.collections_bookmark_rounded),
      label: 'Portofolio',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Profil',
    ),
  ];

  Widget _buildCompetitions() {
    return CompetitionsScreen(
      header: _appHeader,
      store: _competitions,
      projects: _projects,
      membersOf: widget.projectStore.acceptedMembers,
      userName: _notificationRecipient,
      isTeacher: _isTeacherView,
      onCreateTeam: _openDraftForm,
    );
  }

  Widget _buildWorkspace() {
    final project = _workspaceProject;
    if (project == null) {
      return MenuPage(
        header: _appHeader,
        children: [
          HeroBanner(
            eyebrow: _isTeacherView ? 'PANEL PEMBIMBING' : 'RUANG KERJA TIM',
            title: 'Workspace',
            description: 'Atur pekerjaan bersama dan wujudkan ide jadi karya.',
            icon: Icons.view_kanban_rounded,
          ),
          const _WorkspaceAccessState(),
        ],
      );
    }
    final tasks = _teamStore.tasksFor(project.id);
    _chat.watch(project.id);
    final lastMessage = _chat.lastMessage(project.id);
    return WorkspaceScreen(
      onOpenDiscussion: () => _openDiscussion(project),
      discussionPreview: lastMessage == null
          ? null
          : '${lastMessage.sender.split(' ').first}: ${lastMessage.text}',
      header: _appHeader,
      availableProjects: _workspaceProjects,
      selectedProjectId: project.id,
      onProjectChanged: (projectId) =>
          setState(() => _selectedWorkspaceProjectId = projectId),
      projectTitle: project.title,
      members: _workspaceMembers(project),
      tasks: tasks,
      isTeacherView: _isTeacherView,
      onAddTask: (task) {
        _teamStore.addTask(project.id, task);
        _notifications.send(
          recipient: task.assignee,
          sender: _notificationRecipient,
          type: NotificationType.taskAssigned,
          title: 'Tugas baru untukmu',
          body:
              '$_notificationRecipient memberimu tugas “${task.title}” di ${project.title}.',
          projectId: project.id,
        );
      },
      onTaskStatusChanged: (task, status) =>
          _updateWorkspaceTaskStatus(project.id, task, status),
      onEditTask: (task, updated) =>
          _teamStore.updateTask(project.id, task, updated),
      onDeleteTask: (task) {
        _teamStore.removeTask(project.id, task);
        _showMessage(SnackBar(content: Text('Tugas “${task.title}” dihapus.')));
      },
    );
  }

  List<ProjectListing> get _workspaceProjects => _projects.where((project) {
    final name = _isTeacherView ? _currentTeacherName : _profile.name;
    return widget.projectStore.canAccessWorkspace(
      project.id,
      name,
      widget.role,
    );
  }).toList();

  ProjectListing? get _workspaceProject {
    final accessibleProjects = _workspaceProjects;
    if (accessibleProjects.isEmpty) return null;
    final selectedProject = accessibleProjects.where(
      (project) => project.id == _selectedWorkspaceProjectId,
    );
    if (selectedProject.isNotEmpty) return selectedProject.first;
    return accessibleProjects.firstWhere(
      (project) => _teamStore.hasTasks(project.id),
      orElse: () => accessibleProjects.first,
    );
  }

  List<(String, String)> _workspaceMembers(ProjectListing project) {
    final members = <(String, String)>[(project.leader, 'Ketua proyek')];
    for (final name
        in widget.projectStore.acceptedMembers(project.id).skip(1)) {
      if (name != project.leader) members.add((name, 'Anggota tim'));
    }
    if (!members.any((member) => member.$1 == project.teacherName)) {
      members.add((project.teacherName, 'Guru pendamping'));
    }
    return members;
  }

  Widget _buildPortfolio() {
    final completedContributions = [
      for (final entry in _teamStore.taskEntries)
        for (final task in entry.value)
          if (task.status == WorkspaceTaskStatus.done)
            for (final project in _projects)
              if (project.id == entry.key)
                PortfolioItem(
                  owner: task.assignee,
                  title: task.title,
                  category: 'Kontribusi · ${project.title}',
                  description:
                      'Tugas ini diselesaikan sebagai kontribusi pada proyek ${project.title}.',
                  year: DateTime.now().year.toString(),
                  icon: Icons.task_alt_rounded,
                  color: ProjectNexusColors.teal,
                  isContribution: true,
                ),
    ];
    return PortfolioScreen(
      header: _appHeader,
      role: widget.role,
      studentName: _profile.name,
      items: [...completedContributions, ..._teamStore.portfolioItems],
      onAddItem: (item, image) => _teamStore.addPortfolioItem(
        item.copyWith(owner: _profile.name),
        image: image,
      ),
      imageFor: _teamStore.imageFor,
      onEditItem: (item, edited, photo) =>
          _teamStore.updatePortfolioItem(item, edited, photo: photo),
      onDeleteItem: (item) {
        _teamStore.removePortfolioItem(item);
        _showMessage(
          SnackBar(content: Text('“${item.title}” dihapus dari portofolio.')),
        );
      },
    );
  }

  Widget _buildProfile() {
    final name = _profile.name.trim().toLowerCase();
    bool isMe(String other) => other.trim().toLowerCase() == name;
    final doneTasks = [
      for (final entry in _teamStore.taskEntries)
        for (final task in entry.value)
          if (task.status == WorkspaceTaskStatus.done) (entry.key, task),
    ];

    if (_isTeacherView) {
      final mentored = _projects
          .where((project) => isMe(project.teacherName))
          .toList();
      final mentoredIds = {for (final project in mentored) project.id};
      return ProfileScreen(
        header: _appHeader,
        profile: _profile,
        onProfileChanged: _onProfileChanged,
        stats: [
          (
            label: 'Proyek didampingi',
            value: mentored.length,
            icon: Icons.school_outlined,
          ),
          (
            label: 'Menunggu tinjauan',
            value: mentored.where((p) => p.statusAcc == 'pending').length,
            icon: Icons.hourglass_top_rounded,
          ),
          (
            label: 'Tugas tim selesai',
            value: doneTasks.where((t) => mentoredIds.contains(t.$1)).length,
            icon: Icons.task_alt_rounded,
          ),
        ],
      );
    }

    final teams = _projects
        .where((p) => widget.projectStore.isMember(p.id, _profile.name))
        .where((p) => p.statusAcc == 'approved')
        .length;
    final myDone = doneTasks.where((t) => isMe(t.$2.assignee)).length;
    final works = _teamStore.portfolioItems.where((i) => isMe(i.owner)).length;
    final results =
        [
          for (final project in _projects)
            if (project.hasVerifiedResult &&
                widget.projectStore.isMember(project.id, _profile.name))
              project,
        ]..sort(
          (a, b) =>
              (b.resultAt ?? DateTime(0)).compareTo(a.resultAt ?? DateTime(0)),
        );
    return ProfileScreen(
      header: _appHeader,
      profile: _profile,
      onProfileChanged: _onProfileChanged,
      achievements: [
        for (final project in results)
          (
            result: project.result!.label,
            project: project.title,
            event: _eventNameOf(project),
            year: (project.resultAt ?? DateTime.now()).year,
            onCertificate: () => _downloadCertificate(project),
          ),
      ],
      openToInvite: _openToInvite,
      onOpenToInviteChanged: (open) => _publishTalent(openToInvite: open),
      stats: [
        (label: 'Tim proyek', value: teams, icon: Icons.groups_2_outlined),
        (label: 'Tugas selesai', value: myDone, icon: Icons.task_alt_rounded),
        (label: 'Karya', value: works, icon: Icons.collections_outlined),
        (
          label: 'Lomba diikuti',
          value: results.length,
          icon: Icons.workspace_premium_outlined,
        ),
      ],
    );
  }

  /// Versi lama menyimpan keahlian dan minat hanya di perangkat. Bila akun
  /// belum punya profil di database, profil lama itu dipindahkan sekali.
  Future<void> _migrateLegacyProfile() async {
    if (widget.profileDetails.isEmpty) {
      final legacy = await _legacyPreferences.load(_profile.name);
      if (!mounted) return;
      if (legacy != null && !_profileEdited) {
        _onProfileChanged(
          _profile.copyWith(
            bio: legacy.bio,
            skills: legacy.skills,
            interests: legacy.interests,
            weeklyAvailableHours: legacy.weeklyAvailableHours,
          ),
        );
        return;
      }
    }
    _publishTalent();
  }

  bool get _openToInvite =>
      _talents.byName(_profile.name)?.openToInvite ?? true;

  /// Menampilkan profil siswa di Direktori Siswa agar dapat diajak ke tim.
  void _publishTalent({bool? openToInvite}) {
    if (_isTeacherView) return;
    _talents.publish(
      TalentProfile(
        name: _profile.name,
        bio: _profile.bio,
        skills: _profile.skills,
        interests: _profile.interests,
        weeklyHours: _profile.weeklyAvailableHours,
        openToInvite: openToInvite ?? _openToInvite,
      ),
    );
  }

  void _onProfileChanged(ProfileData profile) {
    setState(() {
      _profileEdited = true;
      _profile = profile;
    });
    widget.onProfileSaved?.call(
      ProfileDetails(
        bio: profile.bio,
        institution: profile.institution,
        skills: profile.skills,
        interests: profile.interests,
        weeklyHours: profile.weeklyAvailableHours,
      ),
    );
    if (!_isTeacherView) _publishTalent();
  }

  void _updateWorkspaceTaskStatus(
    String projectId,
    WorkspaceTask task,
    WorkspaceTaskStatus status,
  ) {
    _teamStore.updateTaskStatus(projectId, task, status);
  }

  Widget get _appHeader => AppHeader(
    isTeacherView: _isTeacherView,
    onLogout: _logout,
    notificationButton: _notificationBell,
  );

  Widget _buildDashboard() {
    return MenuPage(
      header: _appHeader,
      bottomPadding: 120,
      children: [
        HeroBanner(
          eyebrow: _greeting.toUpperCase(),
          title: 'Halo, $_firstName',
          subtitle: 'Temukan tim yang tepat.',
          description: 'Ide hebat tumbuh bersama keahlian yang beragam.',
          leading: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: PersonAvatar(_profile.name, radius: 28),
          ),
        ),
        const SizedBox(height: 16),
        _buildStudentOverview(),
        const SizedBox(height: 16),
        if (!_startProgress.isComplete) ...[
          GettingStartedCard(progress: _startProgress, onOpen: _openStartStep),
          const SizedBox(height: 12),
        ],
        _TalentShortcut(onTap: () => _openTalentDirectory()),
        const SizedBox(height: 20),
        DashboardTabBar(
          selectedIndex: _dashboardTab,
          onChanged: (index) => setState(() => _dashboardTab = index),
        ),
        const SizedBox(height: 20),
        if (_dashboardTab == 0) ..._buildProjectFeed(),
        if (_dashboardTab == 1) ..._buildStudentSubmissions(),
        if (_dashboardTab == 2) ..._buildStudentApplications(),
      ],
    );
  }

  Widget _buildStudentOverview() {
    final myProjects = _projects
        .where((project) => project.leader == _profile.name)
        .toList();
    final underReview = myProjects
        .where((project) => project.statusAcc == 'pending')
        .length;
    final approved = myProjects
        .where((project) => project.statusAcc == 'approved')
        .length;
    return Row(
      children: [
        _OverviewMetric(
          label: 'Pengajuan',
          value: myProjects.length,
          icon: Icons.outbox_rounded,
          color: ProjectNexusColors.teal,
        ),
        const SizedBox(width: 10),
        _OverviewMetric(
          label: 'Ditinjau',
          value: underReview,
          icon: Icons.hourglass_top_rounded,
          color: ProjectNexusColors.warning,
        ),
        const SizedBox(width: 10),
        _OverviewMetric(
          label: 'Diterima',
          value: approved,
          icon: Icons.verified_rounded,
          color: ProjectNexusColors.success,
        ),
      ],
    );
  }

  String get _firstName => _profile.name.trim().split(RegExp(r'\s+')).first;

  /// Sapaan sesuai waktu setempat.
  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  Widget _buildTeacherQueue() {
    final pendingProjects = _projects
        .where(
          (project) =>
              project.statusAcc == 'pending' &&
              project.teacherName == _currentTeacherName,
        )
        .toList();

    final pendingResults = _projects
        .where(
          (project) =>
              project.result != null &&
              project.resultStatus == ResultStatus.pending &&
              project.teacherName == _currentTeacherName,
        )
        .toList();

    return MenuPage(
      header: _appHeader,
      children: [
        HeroBanner(
          eyebrow: 'TINJAUAN PROYEK',
          title: 'Antrean persetujuan',
          subtitle:
              '${pendingProjects.length} draf dan ${pendingResults.length} '
              'hasil lomba menunggu',
          description: 'Tinjau ide dan bantu siswa menyempurnakan rencananya.',
          icon: Icons.fact_check_outlined,
        ),
        const SizedBox(height: 24),
        if (pendingProjects.isEmpty)
          const _EmptyApprovalState()
        else
          ...pendingProjects.map(
            (project) => ApprovalRequestCard(
              project: project,
              onApprove: () => _updateProjectStatus(project, 'approved'),
              onReject: () => _rejectProject(project),
            ),
          ),
        const SizedBox(height: 28),
        SectionTitle(
          'Verifikasi hasil lomba',
          trailing: '${pendingResults.length} menunggu',
          subtitle:
              'Periksa foto sertifikat resmi sebelum hasil tampil di '
              'Prestasi Siswa.',
        ),
        const SizedBox(height: 12),
        if (pendingResults.isEmpty)
          const _VerificationEmptyState()
        else
          for (final project in pendingResults)
            _ResultVerificationCard(
              project: project,
              eventName: _eventNameOf(project),
              proof: project.resultProofId == null
                  ? null
                  : _proofs.proofFor(project.resultProofId!),
              onOpenProof: _showProof,
              onApprove: () => _verifyResult(project, true),
              onReject: () => _verifyResult(project, false),
            ),
      ],
    );
  }

  List<Widget> _buildStudentSubmissions() {
    final submissions = _projects
        .where((project) => project.leader == _profile.name)
        .toList();
    if (submissions.isEmpty) {
      return const [_EmptyStudentSubmissionState()];
    }
    return [
      SectionTitle(
        'Pengajuan proyekmu',
        trailing: '${submissions.length} proyek',
        subtitle: 'Pantau status dan masukan guru untuk setiap pengajuan.',
      ),
      const SizedBox(height: 14),
      ...submissions.map(
        (project) => _StudentSubmissionCard(
          project,
          onRevise: project.statusAcc == 'rejected'
              ? () => _reviseProject(project)
              : null,
          onManageApplicants: project.statusAcc == 'approved'
              ? () => _showApplicantManagement(project)
              : null,
          onRecordResult: project.statusAcc == 'approved'
              ? () => _recordResult(project)
              : null,
          onFindMembers:
              project.statusAcc == 'approved' && project.recruitmentOpen
              ? () => _openTalentDirectory(project.id)
              : null,
        ),
      ),
    ];
  }

  List<Widget> _buildStudentApplications() {
    final applications = widget.projectStore.applications
        .where(
          (application) =>
              application.applicantName.toLowerCase() ==
              _profile.name.trim().toLowerCase(),
        )
        .toList()
        .reversed
        .toList();
    if (applications.isEmpty) {
      return const [
        _EmptyDashboardState(
          icon: Icons.mark_email_unread_outlined,
          message: 'Kamu belum mengirim lamaran ke proyek mana pun.',
        ),
      ];
    }

    return applications.map((application) {
      final project = _projects.firstWhere(
        (item) => item.id == application.projectId,
        orElse: () => ProjectListing(
          id: application.projectId,
          title: 'Proyek tidak tersedia',
          leader: '',
          event: '',
          description: '',
          skills: const [],
          teacherName: '',
          statusAcc: 'rejected',
          recruitmentOpen: false,
        ),
      );
      return _StudentApplicationCard(
        project: project,
        application: application,
        onOpenWorkspace: application.status == ProjectApplicationStatus.accepted
            ? () => setState(() {
                _selectedWorkspaceProjectId = application.projectId;
                _navigationIndex = 2;
              })
            : null,
      );
    }).toList();
  }

  /// Filter keahlian dari proyek yang sedang membuka rekrutmen, terbanyak
  /// lebih dulu, sehingga mengikuti jenis lomba apa pun yang ada.
  List<String> get _feedSkillFilters {
    final counts = <String, int>{};
    for (final project in _projects) {
      if (project.statusAcc != 'approved' || !project.recruitmentOpen) continue;
      for (final skill in project.skills) {
        counts[skill] = (counts[skill] ?? 0) + 1;
      }
    }
    final skills = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return [
      'Semua',
      ...skills.take(10),
      if (_selectedSkill != 'Semua' &&
          !skills.take(10).contains(_selectedSkill))
        _selectedSkill,
    ];
  }

  List<Widget> _buildProjectFeed() {
    final recommendations = _visibleProjects;
    return [
      TextField(
        onChanged: (value) => setState(() => _searchQuery = value.trim()),
        decoration: InputDecoration(
          hintText: 'Cari proyek, lomba, atau keahlian',
          prefixIcon: const Icon(Icons.search_rounded),
        ),
      ),
      const SizedBox(height: 14),
      SkillFilterList(
        skills: _feedSkillFilters,
        selectedSkill: _selectedSkill,
        onSelected: (skill) => setState(() => _selectedSkill = skill),
        beginnerOnly: _beginnerOnly,
        onBeginnerOnlyChanged: (value) => setState(() => _beginnerOnly = value),
      ),
      const SizedBox(height: 24),
      SectionTitle(
        'Rekrutmen terbuka',
        trailing: '${recommendations.length} proyek',
        subtitle: 'Diurutkan sesuai keahlian, minat, dan waktu luangmu.',
      ),
      const SizedBox(height: 14),
      if (recommendations.isEmpty)
        const _EmptySearchState()
      else
        for (final (index, recommendation) in recommendations.indexed)
          ProjectCard(
            project: recommendation.project,
            recommendationReason: recommendation.reason,
            members: widget.projectStore.acceptedMembers(
              recommendation.project.id,
            ),
            // Proyek teratas disorot sebagai yang paling cocok.
            featured: index == 0 && recommendations.length > 1,
            onDetails: () => _showProjectDetails(recommendation.project),
          ),
    ];
  }

  Future<void> _showProjectDetails(ProjectListing project) async {
    final application = widget.projectStore.applicationFor(
      project.id,
      _profile.name,
    );
    final isLeader =
        project.leader.toLowerCase() == _profile.name.trim().toLowerCase();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(project.title),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              project.description,
              style: const TextStyle(color: ProjectNexusColors.muted),
            ),
            const SizedBox(height: 16),
            _DetailLine(
              icon: Icons.person_outline_rounded,
              text: 'Ketua: ${project.leader}',
            ),
            _DetailLine(
              icon: Icons.flag_outlined,
              text: 'Target: ${project.event}',
            ),
            _DetailLine(
              icon: Icons.stairs_outlined,
              text: 'Tingkat proyek: ${project.difficulty.label}',
            ),
            _DetailLine(
              icon: Icons.schedule_outlined,
              text:
                  'Komitmen waktu: sekitar ${project.weeklyHours} jam per minggu',
            ),
            _DetailLine(
              icon: Icons.groups_2_outlined,
              text:
                  '${widget.projectStore.acceptedMembers(project.id).length} anggota termasuk ketua',
            ),
            _DetailLine(
              icon: project.recruitmentOpen
                  ? Icons.lock_open_rounded
                  : Icons.lock_outline_rounded,
              text: project.recruitmentOpen
                  ? 'Rekrutmen sedang terbuka.'
                  : 'Rekrutmen sedang ditutup.',
            ),
            if (project.difficulty == ProjectDifficulty.beginner) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ProjectNexusColors.mint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Proyek ini cocok untuk pemula. Kamu tidak harus menguasai semua keahlian sejak awal; tunjukkan minat dan kesiapan untuk belajar.',
                  style: TextStyle(
                    color: ProjectNexusColors.tealDark,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
            if (project.firstStep.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Langkah pertama',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                project.firstStep,
                style: const TextStyle(color: ProjectNexusColors.muted),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Keahlian yang dicari',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: project.skills.map(SkillTag.new).toList(),
            ),
          ],
        ),
        actions: [
          if (isLeader)
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                _showApplicantManagement(project);
              },
              child: const Text('Kelola pelamar'),
            )
          else if (!_isTeacherView)
            FilledButton(
              key: Key('apply_${project.id}'),
              onPressed: application != null || !project.recruitmentOpen
                  ? null
                  : () {
                      final result = widget.projectStore.apply(
                        projectId: project.id,
                        applicantName: _profile.name,
                        role: widget.role,
                        applicantSkills: _profile.skills,
                        applicantPortfolio: _teamStore.portfolioItems
                            .where((item) => item.owner == _profile.name)
                            .toList(),
                      );
                      Navigator.pop(context);
                      final message = switch (result) {
                        WorkflowActionResult.success =>
                          'Lamaran telah dikirim kepada ketua proyek.',
                        WorkflowActionResult.cannotApplyToOwnProject =>
                          'Kamu tidak dapat melamar ke proyek sendiri.',
                        WorkflowActionResult.duplicateApplication =>
                          'Kamu sudah pernah melamar ke proyek ini.',
                        WorkflowActionResult.recruitmentClosed =>
                          'Rekrutmen proyek sudah ditutup.',
                        _ => 'Lamaran tidak dapat dikirim untuk proyek ini.',
                      };
                      _showMessage(SnackBar(content: Text(message)));
                    },
              child: Text(
                application?.status.label ??
                    (project.recruitmentOpen
                        ? 'Ajukan bergabung'
                        : 'Rekrutmen ditutup'),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _showApplicantManagement(ProjectListing project) async {
    await showDialog<void>(
      context: context,
      builder: (context) => ApplicantManagementDialog(
        project: project,
        leaderName: _profile.name,
        role: widget.role,
        store: widget.projectStore,
      ),
    );
  }

  Future<void> _openDraftForm([Competition? competition]) async {
    final submittedProject = await showModalBottomSheet<ProjectListing>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraftProjectSheet(
        studentName: _profile.name,
        teachers: widget.teachers,
        competition: competition,
      ),
    );
    if (submittedProject != null && mounted) {
      final result = widget.projectStore.submit(
        submittedProject,
        submitterName: _profile.name,
        role: widget.role,
      );
      if (result != WorkflowActionResult.success) {
        _showMessage(
          const SnackBar(
            content: Text('Pengajuan proyek tidak dapat disimpan.'),
          ),
        );
        return;
      }
      _showMessage(
        const SnackBar(
          content: Text('Draf terkirim dan menunggu persetujuan guru.'),
        ),
      );
    }
  }

  Future<void> _reviseProject(ProjectListing project) async {
    final revisedProject = await showModalBottomSheet<ProjectListing>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraftProjectSheet(
        studentName: _profile.name,
        projectToRevise: project,
      ),
    );
    if (revisedProject == null || !mounted) return;
    final result = widget.projectStore.resubmit(
      project,
      title: revisedProject.title,
      description: revisedProject.description,
      studentName: _profile.name,
      role: widget.role,
    );
    if (result != WorkflowActionResult.success) {
      _showMessage(
        const SnackBar(content: Text('Revisi proyek tidak dapat dikirim.')),
      );
      return;
    }
    _showMessage(
      const SnackBar(
        content: Text('Revisi terkirim dan menunggu tinjauan guru.'),
      ),
    );
  }

  /// Ketua mengajukan hasil lomba beserta foto sertifikat resmi. Hasil
  /// tampil di Prestasi Siswa setelah diverifikasi guru pendamping.
  Future<void> _recordResult(ProjectListing project) async {
    final existingProof = project.resultProofId == null
        ? null
        : _proofs.proofFor(project.resultProofId!);
    final recorded = await showDialog<(CompetitionResult, String, Uint8List)>(
      context: context,
      builder: (context) =>
          _RecordResultDialog(project: project, proof: existingProof),
    );
    if (recorded == null || !mounted) return;
    final (result, note, proof) = recorded;
    final proofId = identical(proof, existingProof)
        ? project.resultProofId
        : _proofs.save(
            projectId: project.id,
            owner: _profile.name,
            photo: proof,
          );
    final status = widget.projectStore.recordResult(
      projectId: project.id,
      leaderName: _profile.name,
      role: widget.role,
      result: result,
      note: note,
      proofId: proofId,
    );
    _showMessage(
      SnackBar(
        content: Text(
          status == WorkflowActionResult.success
              ? 'Hasil lomba dikirim ke ${project.teacherName} untuk '
                    'diverifikasi.'
              : 'Hasil lomba tidak dapat diajukan.',
        ),
      ),
    );
  }

  /// Guru pendamping menyetujui atau menolak hasil lomba yang diajukan.
  Future<void> _verifyResult(ProjectListing project, bool approve) async {
    String? note;
    if (!approve) {
      note = await showDialog<String>(
        context: context,
        builder: (context) => const _RejectResultDialog(),
      );
      if (note == null || !mounted) return;
    }
    final status = widget.projectStore.verifyResult(
      projectId: project.id,
      teacherName: _currentTeacherName,
      role: widget.role,
      approve: approve,
      note: note,
    );
    _showMessage(
      SnackBar(
        content: Text(switch (status) {
          WorkflowActionResult.success when approve =>
            'Hasil lomba terverifikasi dan tampil di Prestasi Siswa.',
          WorkflowActionResult.success =>
            'Hasil lomba dikembalikan kepada ketua tim.',
          _ => 'Hasil lomba tidak dapat diverifikasi.',
        }),
      ),
    );
  }

  void _showProof(Uint8List photo) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: InteractiveViewer(child: Image.memory(photo)),
      ),
    );
  }

  /// Nama lomba untuk sertifikat: dari Info Lomba bila tertaut.
  String _eventNameOf(ProjectListing project) =>
      _competitions.byId(project.competitionId)?.title ?? project.event;

  Future<void> _downloadCertificate(ProjectListing project) async {
    try {
      await shareCertificate(
        memberName: _profile.name,
        project: project,
        eventName: _eventNameOf(project),
      );
    } on Exception {
      _showMessage(
        const SnackBar(content: Text('Sertifikat gagal dibuat. Coba lagi.')),
      );
    }
  }

  /// Status langkah memulai dihitung dari aktivitas siswa.
  StartProgress get _startProgress {
    final name = _profile.name.trim().toLowerCase();
    bool isMe(String other) => other.trim().toLowerCase() == name;
    final store = widget.projectStore;
    final myTeams = [
      for (final project in _projects)
        if (project.statusAcc == 'approved' &&
            store.isMember(project.id, _profile.name))
          project,
    ];
    return startStepsFor(
      StartFacts(
        profileComplete:
            _profile.bio.trim().length >= 20 && _profile.skills.length >= 3,
        hasPhoto:
            ProfilePhotoScope.maybeOf(context)?.photoFor(_profile.name) != null,
        appliedOrSubmitted:
            store.applications.any((a) => isMe(a.applicantName)) ||
            _projects.any((p) => isMe(p.leader)),
        joinedTeam: myTeams.isNotEmpty,
        finishedTask: _teamStore.taskEntries.any(
          (entry) => entry.value.any(
            (task) =>
                task.status == WorkspaceTaskStatus.done && isMe(task.assignee),
          ),
        ),
        addedWork: _teamStore.portfolioItems.any((i) => isMe(i.owner)),
      ),
    );
  }

  void _openStartStep(StartTarget target) {
    setState(() {
      switch (target) {
        case StartTarget.profile:
          _navigationIndex = 4;
        case StartTarget.feed:
          _navigationIndex = 0;
          _dashboardTab = 0;
        case StartTarget.workspace:
          _navigationIndex = 2;
        case StartTarget.portfolio:
          _navigationIndex = 3;
      }
    });
  }

  /// Proyek milik siswa yang dapat menerima anggota baru.
  List<ProjectListing> get _recruitingProjects => [
    for (final project in _projects)
      if (project.leader.toLowerCase() == _profile.name.toLowerCase() &&
          project.statusAcc == 'approved' &&
          project.recruitmentOpen)
        project,
  ];

  Future<void> _openTalentDirectory([String? projectId]) {
    return Navigator.of(context).push(
      pageRouteWithPhotos<void>(
        context,
        (context) => TalentDirectoryScreen(
          store: _talents,
          me: _profile.name,
          myProjects: _recruitingProjects,
          initialProjectId: projectId,
          isOnTeam: (projectId, name) =>
              widget.projectStore.applicationFor(projectId, name) != null ||
              widget.projectStore.isMember(projectId, name),
          onInvite: _invite,
        ),
      ),
    );
  }

  /// Mengirim ajakan bergabung sebagai notifikasi ke siswa yang dipilih.
  void _invite(ProjectListing project, TalentProfile talent) {
    _notifications.send(
      recipient: talent.name,
      sender: _profile.name,
      type: NotificationType.teamInvite,
      title: 'Ajakan bergabung ke tim',
      body:
          '${_profile.name} mengajakmu bergabung ke “${project.title}” '
          '(${project.event}). Cari proyeknya di Beranda lalu kirim lamaran.',
      projectId: project.id,
    );
    _talents.markInvited(project.id, talent.name);
  }

  Future<void> _openDiscussion(ProjectListing project) {
    return Navigator.of(context).push(
      pageRouteWithPhotos<void>(
        context,
        (context) => TeamDiscussionScreen(
          store: _chat,
          projectId: project.id,
          projectTitle: project.title,
          me: _notificationRecipient,
          members: _workspaceMembers(project),
        ),
      ),
    );
  }

  void _logout() {
    // Pesan dari akun ini tidak boleh terbawa ke akun berikutnya.
    ScaffoldMessenger.of(context).clearSnackBars();
    widget.onLogout();
  }

  /// Menampilkan pesan terbaru dan langsung menggantikan pesan sebelumnya,
  /// sehingga hasil aksi tidak tertahan di belakang antrean snackbar.
  void _showMessage(SnackBar message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(message);
  }

  void _updateProjectStatus(ProjectListing project, String status) {
    final result = widget.projectStore.review(
      project,
      status: status,
      reviewerName: _currentTeacherName,
      role: widget.role,
    );
    if (result != WorkflowActionResult.success) {
      _showMessage(
        const SnackBar(
          content: Text('Hanya guru pendamping proyek yang dapat meninjaunya.'),
        ),
      );
      return;
    }
    _showMessage(
      SnackBar(
        content: Text(
          status == 'approved'
              ? 'Proyek disetujui dan sudah masuk feed.'
              : 'Pengajuan proyek ditolak.',
        ),
      ),
    );
  }

  Future<void> _rejectProject(ProjectListing project) async {
    var noteText = '';
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak pengajuan proyek?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Berikan masukan agar siswa tahu hal yang perlu diperbaiki.',
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('rejection_note'),
              minLines: 2,
              maxLines: 4,
              onChanged: (value) => noteText = value,
              decoration: const InputDecoration(
                labelText: 'Masukan untuk siswa (opsional)',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('confirm_project_rejection'),
            onPressed: () => Navigator.pop(context, noteText.trim()),
            child: const Text('Tolak pengajuan'),
          ),
        ],
      ),
    );
    if (note == null || !mounted) return;
    final reviewResult = widget.projectStore.review(
      project,
      status: 'rejected',
      reviewerName: _currentTeacherName,
      role: widget.role,
      note: note.isEmpty ? null : note,
    );
    if (reviewResult != WorkflowActionResult.success) {
      _showMessage(
        const SnackBar(
          content: Text('Hanya guru pendamping proyek yang dapat meninjaunya.'),
        ),
      );
      return;
    }
    _showMessage(
      const SnackBar(content: Text('Pengajuan ditolak dan siswa diberi tahu.')),
    );
  }
}

class _StudentSubmissionCard extends StatelessWidget {
  const _StudentSubmissionCard(
    this.project, {
    this.onRevise,
    this.onManageApplicants,
    this.onRecordResult,
    this.onFindMembers,
  });

  final ProjectListing project;
  final VoidCallback? onRevise;
  final VoidCallback? onManageApplicants;
  final VoidCallback? onRecordResult;
  final VoidCallback? onFindMembers;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (project.statusAcc) {
      'approved' => ('Disetujui', ProjectNexusColors.success),
      'rejected' => ('Perlu diperbaiki', ProjectNexusColors.error),
      _ => ('Menunggu tinjauan', ProjectNexusColors.warning),
    };
    return Card(
      key: Key('student_submission_${project.title}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                StatusPill(label: label, color: color),
                if (project.result case final result?)
                  StatusPill(
                    label:
                        'Hasil: ${result.label} · '
                        '${(project.resultStatus ?? ResultStatus.pending).label}',
                    color: switch (project.resultStatus) {
                      ResultStatus.verified => ProjectNexusColors.success,
                      ResultStatus.rejected => ProjectNexusColors.error,
                      _ => ProjectNexusColors.warning,
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              project.title,
              style: const TextStyle(
                color: ProjectNexusColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              project.description,
              style: const TextStyle(
                color: ProjectNexusColors.muted,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Guru pendamping: ${project.teacherName}',
              style: const TextStyle(
                color: ProjectNexusColors.muted,
                fontSize: 12,
              ),
            ),
            if (project.reviewNote != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ProjectNexusColors.field,
                  borderRadius: BorderRadius.circular(10),
                  border: const Border(
                    left: BorderSide(color: ProjectNexusColors.error, width: 3),
                  ),
                ),
                child: Text(
                  'Masukan guru: ${project.reviewNote}',
                  style: const TextStyle(
                    color: ProjectNexusColors.ink,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ),
            ],
            if (onRevise != null) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: Key('revise_submission_${project.title}'),
                  onPressed: onRevise,
                  child: const Text('Perbaiki dan kirim ulang'),
                ),
              ),
            ],
            if (onManageApplicants != null) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  key: Key('manage_applicants_${project.id}'),
                  onPressed: onManageApplicants,
                  child: Text(
                    'Kelola pelamar (${project.recruitmentOpen ? 'rekrutmen terbuka' : 'rekrutmen ditutup'})',
                  ),
                ),
              ),
            ],
            if (onFindMembers != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  key: Key('find_members_${project.id}'),
                  onPressed: onFindMembers,
                  icon: const Icon(Icons.person_search_rounded),
                  label: const Text('Cari anggota di Direktori Siswa'),
                ),
              ),
            ],
            if (project.resultStatus == ResultStatus.rejected &&
                (project.resultReviewNote ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Catatan guru: ${project.resultReviewNote}',
                style: const TextStyle(
                  color: ProjectNexusColors.error,
                  fontSize: 13,
                ),
              ),
            ],
            // Hasil yang sudah terverifikasi tidak dapat diubah siswa.
            if (onRecordResult != null &&
                project.resultStatus != ResultStatus.verified) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  key: Key('record_result_${project.id}'),
                  onPressed: onRecordResult,
                  icon: const Icon(Icons.emoji_events_outlined),
                  label: Text(switch (project.resultStatus) {
                    null => 'Ajukan hasil lomba',
                    ResultStatus.rejected => 'Perbaiki hasil lomba',
                    _ => 'Ubah pengajuan hasil',
                  }),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  const _OverviewMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                '$value',
                style: const TextStyle(
                  color: ProjectNexusColors.ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ProjectNexusColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyStudentSubmissionState extends StatelessWidget {
  const _EmptyStudentSubmissionState();

  @override
  Widget build(BuildContext context) {
    return const _EmptyDashboardState(
      icon: Icons.inbox_outlined,
      message: 'Belum ada pengajuan proyek.\nAjukan ide proyek untuk mendapatkan tinjauan guru.',
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState();

  @override
  Widget build(BuildContext context) {
    return const _EmptyDashboardState(
      icon: Icons.search_off_rounded,
      message: 'Belum ada proyek yang cocok.',
    );
  }
}

class _EmptyApprovalState extends StatelessWidget {
  const _EmptyApprovalState();

  @override
  Widget build(BuildContext context) {
    return const _EmptyDashboardState(
      icon: Icons.task_alt_rounded,
      message: 'Tidak ada draf yang menunggu persetujuan.',
    );
  }
}

class _WorkspaceAccessState extends StatelessWidget {
  const _WorkspaceAccessState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 32,
              color: ProjectNexusColors.muted,
            ),
            SizedBox(height: 14),
            Text(
              'Workspace belum tersedia',
              style: TextStyle(
                color: ProjectNexusColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Akses diberikan kepada ketua, anggota yang diterima, dan guru pendamping setelah proyek disetujui.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ProjectNexusColors.muted,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDashboardState extends StatelessWidget {
  const _EmptyDashboardState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Column(
        children: [
          Icon(icon, size: 32, color: ProjectNexusColors.muted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ProjectNexusColors.muted,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentApplicationCard extends StatelessWidget {
  const _StudentApplicationCard({
    required this.project,
    required this.application,
    this.onOpenWorkspace,
  });

  final ProjectListing project;
  final ProjectApplication application;
  final VoidCallback? onOpenWorkspace;

  @override
  Widget build(BuildContext context) {
    final color = switch (application.status) {
      ProjectApplicationStatus.pending => ProjectNexusColors.warning,
      ProjectApplicationStatus.accepted => ProjectNexusColors.success,
      ProjectApplicationStatus.rejected => ProjectNexusColors.error,
    };
    return Card(
      key: Key('student_application_${application.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    project.title,
                    style: const TextStyle(
                      color: ProjectNexusColors.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                StatusPill(label: application.status.label, color: color),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Ketua proyek: ${project.leader}',
              style: const TextStyle(
                color: ProjectNexusColors.muted,
                fontSize: 13,
              ),
            ),
            if (onOpenWorkspace != null) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('open_application_workspace'),
                  onPressed: onOpenWorkspace,
                  child: const Text('Buka workspace'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: ProjectNexusColors.muted),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

/// Dialog ketua untuk memilih hasil lomba, menulis catatan, dan mengunggah
/// foto sertifikat resmi dari penyelenggara sebagai bukti.
class _RecordResultDialog extends StatefulWidget {
  const _RecordResultDialog({required this.project, this.proof});

  final ProjectListing project;

  /// Bukti yang sudah pernah diunggah, bila ada.
  final Uint8List? proof;

  @override
  State<_RecordResultDialog> createState() => _RecordResultDialogState();
}

class _RecordResultDialogState extends State<_RecordResultDialog> {
  late CompetitionResult? _result = widget.project.result;
  late final _note = TextEditingController(text: widget.project.resultNote);
  late Uint8List? _proof = widget.proof;
  String? _proofError;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick(PhotoSource source) async {
    try {
      final photo = await PhotoPicker.instance.pick(source);
      if (photo == null || !mounted) return;
      if (photo.length > PhotoPicker.maxBytes) {
        setState(() => _proofError = 'Ukuran foto melebihi 700 KB.');
        return;
      }
      setState(() {
        _proof = photo;
        _proofError = null;
      });
    } on Exception {
      if (mounted) setState(() => _proofError = 'Foto tidak dapat dibuka.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final proof = _proof;
    return AlertDialog(
      scrollable: true,
      title: const Text('Ajukan hasil lomba'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.project.title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Hasil akan diperiksa ${widget.project.teacherName} sebelum tampil '
            'di Prestasi Siswa dan sertifikat dapat diunduh.',
            style: const TextStyle(
              color: ProjectNexusColors.muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final result in CompetitionResult.values)
                ChoiceChip(
                  key: Key('result_${result.name}'),
                  label: Text(result.label),
                  selected: _result == result,
                  onSelected: (_) => setState(() => _result = result),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('result_note'),
            controller: _note,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Catatan (opsional)',
              hintText: 'Contoh: Penampilan terbaik kategori kostum.',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Foto sertifikat resmi',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text(
            'Foto sertifikat atau piagam dari penyelenggara lomba sebagai bukti.',
            style: TextStyle(color: ProjectNexusColors.muted, fontSize: 12.5),
          ),
          const SizedBox(height: 8),
          if (proof != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                proof,
                key: const Key('result_proof_preview'),
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                key: const Key('result_proof_camera'),
                onPressed: () => _pick(PhotoSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Kamera'),
              ),
              OutlinedButton.icon(
                key: const Key('result_proof_gallery'),
                onPressed: () => _pick(PhotoSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galeri'),
              ),
            ],
          ),
          if (_proofError case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                error,
                style: const TextStyle(
                  color: ProjectNexusColors.error,
                  fontSize: 12.5,
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('result_save'),
          onPressed: _result == null || proof == null
              ? null
              : () => Navigator.pop(context, (_result!, _note.text, proof)),
          child: const Text('Kirim ke guru'),
        ),
      ],
    );
  }
}

/// Catatan guru saat mengembalikan hasil lomba kepada ketua tim.
class _RejectResultDialog extends StatefulWidget {
  const _RejectResultDialog();

  @override
  State<_RejectResultDialog> createState() => _RejectResultDialogState();
}

class _RejectResultDialogState extends State<_RejectResultDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tolak hasil lomba'),
      content: TextField(
        key: const Key('result_reject_note'),
        controller: _note,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        decoration: const InputDecoration(
          labelText: 'Alasan penolakan',
          hintText: 'Contoh: Foto sertifikat tidak terbaca.',
          alignLabelWithHint: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('result_reject_save'),
          onPressed: () => Navigator.pop(context, _note.text.trim()),
          child: const Text('Kembalikan ke siswa'),
        ),
      ],
    );
  }
}

class _VerificationEmptyState extends StatelessWidget {
  const _VerificationEmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Text(
        'Tidak ada hasil lomba yang menunggu verifikasi.',
        textAlign: TextAlign.center,
        style: TextStyle(color: ProjectNexusColors.muted),
      ),
    );
  }
}

/// Hasil lomba yang diajukan ketua tim, lengkap dengan foto sertifikatnya.
class _ResultVerificationCard extends StatelessWidget {
  const _ResultVerificationCard({
    required this.project,
    required this.eventName,
    required this.proof,
    required this.onOpenProof,
    required this.onApprove,
    required this.onReject,
  });

  final ProjectListing project;
  final String eventName;
  final Uint8List? proof;
  final ValueChanged<Uint8List> onOpenProof;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final proof = this.proof;
    return Card(
      key: Key('verify_${project.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusPill(
              label: 'Diajukan: ${project.result!.label}',
              color: ProjectNexusColors.warning,
            ),
            const SizedBox(height: 10),
            Text(
              project.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              '$eventName · Ketua: ${project.leader}',
              style: const TextStyle(
                color: ProjectNexusColors.muted,
                fontSize: 12.5,
              ),
            ),
            if ((project.resultNote ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(project.resultNote!, style: const TextStyle(fontSize: 13)),
            ],
            const SizedBox(height: 12),
            if (proof != null)
              InkWell(
                key: Key('verify_proof_${project.id}'),
                onTap: () => onOpenProof(proof),
                borderRadius: BorderRadius.circular(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    proof,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ProjectNexusColors.field,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  project.resultProofId == null
                      ? 'Belum ada foto sertifikat. Hasil ini dicatat sebelum '
                            'verifikasi diwajibkan.'
                      : 'Memuat foto sertifikat…',
                  style: const TextStyle(
                    color: ProjectNexusColors.muted,
                    fontSize: 13,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: Key('verify_reject_${project.id}'),
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ProjectNexusColors.error,
                    ),
                    child: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: Key('verify_approve_${project.id}'),
                    onPressed: onApprove,
                    child: const Text('Setujui'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Pintasan dari Beranda ke Direktori Siswa.
class _TalentShortcut extends StatelessWidget {
  const _TalentShortcut({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ProjectNexusColors.mint,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        key: const Key('open_talent_directory'),
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(AppSpacing.card),
          child: Row(
            children: [
              Icon(
                Icons.diversity_3_rounded,
                color: ProjectNexusColors.tealDark,
                size: 30,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Direktori Siswa',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: ProjectNexusColors.tealDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Cari rekan tim sesuai keahlian lalu ajak bergabung.',
                      style: TextStyle(
                        color: ProjectNexusColors.tealDark,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: ProjectNexusColors.tealDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
