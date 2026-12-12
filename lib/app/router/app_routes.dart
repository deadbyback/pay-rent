/// Route paths. Notification deep links will target these.
abstract final class AppRoutes {
  static const month = '/month';
  static const meters = '/meters';
  static const bills = '/bills';
  static const more = '/more';

  /// First screen of a fresh install: language, then the first place.
  static const welcome = '/welcome';

  /// First-run wizard: the place and its meters.
  static const onboarding = '/onboarding';

  static const property = '/property';

  static const meterNew = '/meters/new';
  static String meterDetail(String id) => '/meters/$id';
  static String meterEdit(String id) => '/meters/$id/edit';
  static String meterReplace(String id) => '/meters/$id/replace';

  /// Who takes the meter's readings and how.
  static String meterSupplier(String id) => '/meters/$id/supplier';

  /// A new reading; with [scan], the camera opens right away.
  static String readingNew(String meterId, {bool scan = false}) =>
      '/meters/$meterId/readings/new${scan ? '?scan=1' : ''}';
  static String readingEdit(String meterId, String readingId) =>
      '/meters/$meterId/readings/$readingId';

  static const tariffs = '/tariffs';

  /// A new charge, optionally filled from a suggestion.
  static String chargeNew({String? presetId}) => presetId == null
      ? '/tariffs/new'
      : '/tariffs/new?preset=${Uri.encodeQueryComponent(presetId)}';
  static String chargeEdit(String id) => '/tariffs/$id';

  /// The bill of a month, by its `YYYY-MM` key; with [pay], the payment
  /// dialog opens right away.
  static String bill(String periodKey, {bool pay = false}) =>
      '/bills/$periodKey${pay ? '?pay=1' : ''}';

  /// Export preview of a month's bill: PDF or image, then share.
  static String billExport(String periodKey) => '/bills/$periodKey/export';

  static const reminders = '/reminders';

  static const backup = '/backup';

  /// Sign in and switch sync on.
  static const account = '/account';

  /// Spending and usage over several months.
  static const report = '/report';

  static const feedback = '/feedback';

  /// App and bill language.
  static const language = '/language';
}
