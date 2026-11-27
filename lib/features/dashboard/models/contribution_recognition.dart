import 'workspace_task.dart';

class MemberContribution {
  const MemberContribution({
    required this.memberName,
    required this.assignedTaskCount,
    required this.completedTaskCount,
  });

  final String memberName;
  final int assignedTaskCount;
  final int completedTaskCount;

  double get progress =>
      assignedTaskCount == 0 ? 0 : completedTaskCount / assignedTaskCount;
}

class ContributionRecognition {
  const ContributionRecognition._();

  static List<MemberContribution> summarize({
    required Iterable<String> memberNames,
    required Iterable<WorkspaceTask> tasks,
  }) {
    return memberNames.map((memberName) {
      final memberTasks = tasks
          .where((task) => task.assignee == memberName)
          .toList();
      final completedCount = memberTasks
          .where((task) => task.status == WorkspaceTaskStatus.done)
          .length;
      return MemberContribution(
        memberName: memberName,
        assignedTaskCount: memberTasks.length,
        completedTaskCount: completedCount,
      );
    }).toList();
  }
}
