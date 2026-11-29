/// Route paths. Notification deep links will target these.
abstract final class AppRoutes {
  static const month = '/month';
  static const meters = '/meters';
  static const bills = '/bills';
  static const more = '/more';

  /// First-run wizard: the place and its meters.
  static const onboarding = '/onboarding';

  static const property = '/property';

  static const meterNew = '/meters/new';
  static String meterEdit(String id) => '/meters/$id';
}
