import 'package:flutter/widgets.dart' show IconData;
import 'package:material_symbols_icons/symbols.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';
import 'package:pay_rent/l10n/l10n.dart';

extension SupplierLabels on AppLocalizations {
  String _dayInRange(int day) =>
      day > 0 ? supplierDayOfMonth(day) : supplierDayFromEnd(-day);

  /// "Accepted from day 1 to day 5", "…to day 3 of the next month".
  String supplierWindowText(SubmissionWindow window) => window.spansMonths
      ? supplierWindowNextMonth(
          _dayInRange(window.fromDay),
          _dayInRange(window.toDay),
        )
      : supplierWindowSameMonth(
          _dayInRange(window.fromDay),
          _dayInRange(window.toDay),
        );

  /// A day in a picker: `5`, `Last day`, `Day before last`.
  String supplierDayOption(int day) =>
      day > 0 ? '$day' : supplierDayFromEndOption(-day);

  String channelName(ChannelKind kind) => switch (kind) {
    ChannelKind.telegram => 'Telegram',
    ChannelKind.viber => 'Viber',
    ChannelKind.app => channelApp,
    ChannelKind.webForm => channelWebForm,
    ChannelKind.cabinet => channelCabinet,
    ChannelKind.phone => channelPhone,
    ChannelKind.other => channelLink,
  };
}

IconData channelIcon(ChannelKind kind) => switch (kind) {
  ChannelKind.telegram || ChannelKind.viber => Symbols.chat_rounded,
  ChannelKind.app => Symbols.install_mobile_rounded,
  ChannelKind.webForm => Symbols.edit_note_rounded,
  ChannelKind.cabinet => Symbols.account_circle_rounded,
  ChannelKind.phone => Symbols.call_rounded,
  ChannelKind.other => Symbols.link_rounded,
};

/// What a channel points to, for the list: a host, a bot or a phone number.
String channelTarget(SupplierChannel channel) => switch (channel.uri.scheme) {
  'tel' => channel.uri.path,
  // Viber's own links, like `viber://pa?chatURI=bot`, name the bot in the
  // query; their host is only the screen to open.
  'viber' => switch (channel.uri.queryParameters['chatURI'] ??
      channel.uri.queryParameters['uri']) {
    final String bot => '@$bot',
    null => 'Viber',
  },
  _ when channel.uri.host == 't.me' => '@${channel.uri.pathSegments.first}',
  _ => channel.uri.host.replaceFirst(RegExp(r'^www\.'), ''),
};
