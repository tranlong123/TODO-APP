/// Định nghĩa path tập trung cho go_router.
class RoutesPath {
  RoutesPath._();

  static const String splash = '/splash';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String notifications = '/notifications';
  static const String project = '/project/:projectId';
  static const String task = '/task/:taskId';

  static String projectOf(String projectId) => '/project/$projectId';
  static String taskOf(String taskId) => '/task/$taskId';
}

class RoutesName {
  RoutesName._();

  static const String splash = 'splash';
  static const String signIn = 'signIn';
  static const String signUp = 'signUp';
  static const String home = 'home';
  static const String profile = 'profile';
  static const String notifications = 'notifications';
  static const String project = 'project';
  static const String task = 'task';
}
