import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/settings/presentation/language_names.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Applies the language policy once at start and says, once, when it
/// replaced the user's language.
class LanguageNoticeHost extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LanguageNoticeHost> createState() => _LanguageNoticeHostState();
}

class _LanguageNoticeHostState extends ConsumerState<LanguageNoticeHost> {
  @override
  void initState() {
    super.initState();
    // Not during build: it writes a setting and a provider.
    unawaited(
      Future.microtask(
        () => ref.read(languageControllerProvider.notifier).applyPolicy(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(languageNoticeProvider, (_, language) {
      if (language == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.languageChangedNotice(language.nativeName),
          ),
        ),
      );
      ref.read(languageNoticeProvider.notifier).clear();
    });
    return widget.child;
  }
}
