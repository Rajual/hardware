import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart' hide test, group, setUp, tearDown;
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/contrast.dart';

final _cfg = ExploreConfig(numRuns: 100);

void main() {
  // Feature: native-hardware-showcase-app, Property 29: Contraste de las paletas
  // Validates: Requirements 17.9, 18.5
  Glados2(any.bool, any.intInRange(0, 1000), _cfg).test(
    'Property 29: todo par texto/fondo cumple 4.5:1 (estándar) o 7:1 (alto contraste)',
    (highContrast, index) {
      final palette = highContrast
          ? AppPalette.highContrast
          : AppPalette.standard;
      final required = highContrast ? kMinContrastHigh : kMinContrastStandard;
      final pairs = palette.pairs;
      final pair = pairs[index % pairs.length];

      ft.expect(palette.minContrast, required);
      ft.expect(
        pair.ratio,
        greaterThanOrEqualTo(required),
        reason:
            '${pair.name} (${highContrast ? "alto contraste" : "estándar"})',
      );
      ft.expect(
        contrastRatio(pair.foreground, pair.background),
        greaterThanOrEqualTo(required),
      );
    },
  );

  // Feature: native-hardware-showcase-app, Property 29: Contraste de las paletas
  // Validates: Requirements 17.9, 18.5
  test(
    'Property 29: el ColorScheme del tema usa pares que cumplen el mínimo',
    () {
      for (final hc in [false, true]) {
        final theme = AppTheme.forMode(highContrast: hc);
        final min = hc ? kMinContrastHigh : kMinContrastStandard;
        final s = theme.colorScheme;
        for (final r in [
          contrastRatio(s.onSurface, s.surface),
          contrastRatio(s.onPrimary, s.primary),
          contrastRatio(s.onError, s.error),
        ]) {
          ft.expect(r, greaterThanOrEqualTo(min));
        }
      }
    },
  );
}
