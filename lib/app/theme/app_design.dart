import 'package:material_ui/material_ui.dart';

/// Which interface design a theme belongs to, so that widgets shared by the
/// classic and the new design can tell them apart without a provider.
class AppDesign extends ThemeExtension<AppDesign> {
  const new({required this.fresh});

  static const classic = AppDesign(fresh: false);
  static const freshDesign = AppDesign(fresh: true);

  /// The new ("L") design.
  final bool fresh;

  @override
  AppDesign copyWith({bool? fresh}) => AppDesign(fresh: fresh ?? this.fresh);

  @override
  AppDesign lerp(AppDesign? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

extension AppDesignContext on BuildContext {
  /// Whether the new design is on; the classic one without the extension.
  bool get isFreshDesign =>
      Theme.of(this).extension<AppDesign>()?.fresh ?? false;
}
