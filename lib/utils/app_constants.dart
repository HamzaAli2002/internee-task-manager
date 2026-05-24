class AppConstants {
  static const String appName = 'Internee Task Manager';
  static const String appTagline = 'INTERNEE.PK';

  static const String usersCollection = 'users';
  static const String tasksCollection = 'tasks';

  static const String roleAdmin = 'Admin';
  static const String roleIntern = 'Intern';

  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In Progress';
  static const String statusSubmitted = 'Submitted';
  static const String statusApproved = 'Approved';
  static const String statusRejected = 'Rejected';

  static const List<String> taskStatuses = [
    statusPending, statusInProgress, statusSubmitted, statusApproved, statusRejected];

  static const String priorityLow = 'Low';
  static const String priorityMedium = 'Medium';
  static const String priorityHigh = 'High';

  static const List<String> taskPriorities = [priorityLow, priorityMedium, priorityHigh];
  static const List<String> userRoles = [roleAdmin, roleIntern];
}
