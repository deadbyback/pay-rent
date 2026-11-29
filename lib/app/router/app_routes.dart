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
  static String meterDetail(String id) => '/meters/$id';
  static String meterEdit(String id) => '/meters/$id/edit';
  static String meterReplace(String id) => '/meters/$id/replace';
  static String readingNew(String meterId) => '/meters/$meterId/readings/new';
  static String readingEdit(String meterId, String readingId) =>
      '/meters/$meterId/readings/$readingId';
}
