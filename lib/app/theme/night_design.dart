import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the app shows the "Night" design: the dark theme of the tenant
/// palette, the Night shell and the fresh layouts in Night colors.
///
/// Override with `false` to get the classic and "L" designs with their own
/// test and theme mode; the old designs go once "Night" has shipped.
final nightDesignProvider = Provider<bool>((ref) => true);
