import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/presentation/meter_type_style.dart';

/// A meter type's icon in a circle of its utility color.
class UtilityIcon extends StatelessWidget {
  const new(this.type, {this.size = 40, super.key});

  final MeterType type;

  /// Circle diameter: 40 in lists, 24 in tables.
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = type.palette(Theme.of(context).extension<UtilityColors>()!);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.container,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(
        type.icon,
        size: size * 0.6,
        color: palette.onContainer,
        fill: type.iconFilled ? 1 : 0,
      ),
    );
  }
}
