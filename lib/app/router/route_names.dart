/// Canonical route paths, also used by widget deep links.
abstract final class RouteNames {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String habits = '/habits';
  static const String habitCreate = '$habits/new';
  static const String habitDetails = '$habits/:id';
  static const String habitEdit = '$habitDetails/edit';
  static const String stats = '/stats';
  static const String profile = '/profile';

  static String habitDetailsPath(String id) => '$habits/$id';

  static String habitEditPath(String id) => '$habits/$id/edit';
}
