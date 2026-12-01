import 'dart:math' as math;

import 'package:avenor/design_system/tokens/k_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.2 relative luminance and contrast ratio assertions matching
/// `docs/04-design/DESIGN_SYSTEM.md` §4.
double _linearize(double channel) {
  return channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color c) {
  final r = _linearize(c.r);
  final g = _linearize(c.g);
  final b = _linearize(c.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('DESIGN_SYSTEM §4 WCAG 2.2 contrast assertions', () {
    const light = KColors.light;
    const dark = KColors.dark;

    test('light mode text pairings meet AA (>= 4.5)', () {
      expect(contrastRatio(light.textPrimary, light.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.textPrimary, light.surface), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.textPrimary, light.divider), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.textPrimary, light.surfaceSecondary), greaterThanOrEqualTo(4.5));

      expect(contrastRatio(light.textSecondary, light.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.textSecondary, light.surface), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.textSecondary, light.surfaceSecondary), greaterThanOrEqualTo(4.5));

      expect(contrastRatio(light.onPrimaryAction, light.primaryAction), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.onPrimaryAction, light.primaryActionPressed), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.accentText, light.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.accentText, light.surface), greaterThanOrEqualTo(4.5));
    });

    test('light mode non-text UI boundaries meet >= 3.0', () {
      expect(contrastRatio(light.controlBorder, light.surface), greaterThanOrEqualTo(3.0));
      expect(contrastRatio(light.controlBorder, light.background), greaterThanOrEqualTo(3.0));
      expect(contrastRatio(light.selectedIndicator, light.background), greaterThanOrEqualTo(3.0));
    });

    test('light mode status & severity text meet AA (>= 4.5)', () {
      expect(contrastRatio(light.successText, light.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.warningText, light.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.dangerText, light.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.infoText, light.background), greaterThanOrEqualTo(4.5));

      expect(contrastRatio(light.successText, light.successTint), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.warningText, light.warningTint), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.dangerText, light.dangerTint), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.infoText, light.infoTint), greaterThanOrEqualTo(4.5));

      expect(contrastRatio(light.severityCritical, light.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.severityMajor, light.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.severityMinor, light.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(light.severityCosmetic, light.background), greaterThanOrEqualTo(4.5));
    });

    test('dark mode text & UI boundaries meet WCAG thresholds', () {
      expect(contrastRatio(dark.textPrimary, dark.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.textPrimary, dark.surface), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.textPrimary, dark.surfaceElevated), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.textPrimary, dark.surfaceSecondary), greaterThanOrEqualTo(4.5));

      expect(contrastRatio(dark.textSecondary, dark.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.textSecondary, dark.surface), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.textSecondary, dark.surfaceElevated), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.textSecondary, dark.surfaceSecondary), greaterThanOrEqualTo(4.5));

      expect(contrastRatio(dark.onPrimaryAction, dark.primaryAction), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.onPrimaryAction, dark.primaryActionPressed), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.accentText, dark.background), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.accentText, dark.surface), greaterThanOrEqualTo(4.5));

      expect(contrastRatio(dark.controlBorder, dark.surface), greaterThanOrEqualTo(3.0));
      expect(contrastRatio(dark.controlBorder, dark.background), greaterThanOrEqualTo(3.0));

      expect(contrastRatio(dark.successText, dark.surface), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.warningText, dark.surface), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.dangerText, dark.surface), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.dangerElevatedText, dark.surfaceElevated), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(dark.infoText, dark.surface), greaterThanOrEqualTo(4.5));
    });
  });
}
