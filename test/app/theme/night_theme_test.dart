import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/drum_colors.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';

/// WCAG relative luminance contrast of two opaque colors.
double _contrast(Color a, Color b) {
  double luminance(Color c) {
    double channel(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(c.r) +
        0.7152 * channel(c.g) +
        0.0722 * channel(c.b);
  }

  final l1 = luminance(a);
  final l2 = luminance(b);
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

void main() {
  final palettes = {
    'zakat': NightTokens.zakat,
    'ice': NightTokens.ice,
    'brand': NightTokens.brand,
  };

  for (final entry in palettes.entries) {
    final name = entry.key;
    final t = entry.value;

    group('$name palette', () {
      test('text is readable on the backgrounds', () {
        for (final bg in [t.bg, t.surface, t.surfaceHigh]) {
          expect(_contrast(NightTokens.text, bg), greaterThanOrEqualTo(4.5));
          expect(
            _contrast(NightTokens.textMuted, bg),
            greaterThanOrEqualTo(4.5),
          );
        }
      });

      test('statuses and utilities are readable on cards', () {
        final colors = [
          t.plus,
          t.due,
          t.danger,
          t.cold,
          t.hot,
          t.electricity,
          t.gas,
          t.heating,
        ];
        for (final color in colors) {
          expect(_contrast(color, t.surface), greaterThanOrEqualTo(4.5));
          expect(_contrast(color, t.surfaceHigh), greaterThanOrEqualTo(4.5));
        }
      });

      test('text on the plate is readable on both gradient ends', () {
        expect(_contrast(t.onPlate, t.plateFrom), greaterThanOrEqualTo(4.5));
        expect(_contrast(t.onPlate, t.plateTo), greaterThanOrEqualTo(4.5));
      });

      test('control borders reach 3:1 on cards and background', () {
        expect(_contrast(t.borderStrong, t.surface), greaterThanOrEqualTo(3));
        expect(_contrast(t.borderStrong, t.bg), greaterThanOrEqualTo(3));
      });

      test('the theme carries the tokens and the drum', () {
        final theme = AppTheme.night(t);
        expect(theme.brightness, Brightness.dark);
        expect(theme.scaffoldBackgroundColor, t.bg);
        expect(theme.extension<NightTokens>(), t);
        expect(theme.extension<DrumColors>(), NightTokens.drum);
        expect(theme.extension<UtilityColors>()!.coldWater.accent, t.cold);
      });
    });
  }

  test('the type scale has nothing below 12', () {
    final text = AppTheme.night(NightTokens.zakat).textTheme;
    final styles = [
      text.headlineSmall,
      text.titleLarge,
      text.titleMedium,
      text.titleSmall,
      text.bodyLarge,
      text.bodyMedium,
      text.bodySmall,
      text.labelLarge,
      text.labelMedium,
      text.labelSmall,
    ];
    for (final style in styles) {
      expect(style!.fontSize, greaterThanOrEqualTo(12));
      expect(style.fontFamily, 'Rubik');
    }
  });

  test('drum digits stay white on both cell colors', () {
    expect(
      _contrast(NightTokens.drum.digit, NightTokens.drum.fractionCell),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(NightTokens.drum.digit, NightTokens.drum.cell),
      greaterThanOrEqualTo(4.5),
    );
  });
}
