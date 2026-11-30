import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';

/// How a supplier takes readings. Ordered from the quickest to use.
enum ChannelKind {
  telegram,
  viber,
  app,
  webForm,
  cabinet,
  phone,

  /// A link the user typed in.
  other;

  static ChannelKind fromName(String value) =>
      values.firstWhere((k) => k.name == value, orElse: () => other);
}

/// One place to send readings to: a bot, a form, an app or a number.
class SupplierChannel {
  const new({required this.kind, required this.uri});

  final ChannelKind kind;

  /// `https://…` for bots, forms, cabinets and store pages; `tel:…` for
  /// phone lines.
  final Uri uri;

  /// A channel the user typed in: an `https://` link or a phone number.
  /// `null` when it is neither.
  static SupplierChannel? custom(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;
    final phone = value.replaceAll(RegExp(r'[\s()\-]'), '');
    if (RegExp(r'^\+?\d{5,15}$').hasMatch(phone)) {
      return SupplierChannel(
        kind: ChannelKind.phone,
        uri: Uri(scheme: 'tel', path: phone),
      );
    }
    final link = Uri.tryParse(value.contains('://') ? value : 'https://$value');
    if (link == null ||
        !{'http', 'https'}.contains(link.scheme) ||
        !link.host.contains('.')) {
      return null;
    }
    final host = link.host.toLowerCase();
    return SupplierChannel(
      kind: host == 't.me'
          ? ChannelKind.telegram
          : host.contains('viber')
          ? ChannelKind.viber
          : ChannelKind.other,
      uri: link,
    );
  }
}

/// A utility company that takes meter readings, from the bundled
/// directory (assets/suppliers/ua.json).
class Supplier {
  const new({
    required this.id,
    required this.names,
    required this.meterTypes,
    required this.window,
    required this.channels,
    required this.regions,
    this.accountDigits,
  });

  /// Stable id kept on meters, like `gas.grmu`.
  final String id;

  /// Name by language code; `uk` is always there.
  final Map<String, String> names;

  final Set<MeterType> meterTypes;
  final SubmissionWindow window;

  /// Quickest first.
  final List<SupplierChannel> channels;

  /// Where it operates, in Ukrainian, for display.
  final String regions;

  /// Length of the account number, when the supplier has one format.
  final int? accountDigits;

  String nameIn(String languageCode) =>
      names[languageCode] ?? names['en'] ?? names['uk']!;
}
