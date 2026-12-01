import 'package:flutter/material.dart';

/// AVENOR semantic color tokens (`DESIGN_SYSTEM.md` §2).
///
/// Brand hexes (Architectural Warmth): Limestone `#F4F0E8`, Warm Charcoal
/// `#302B28`, Burnished Copper `#A65F3F`, Stone Taupe `#D8CFC2`,
/// Warm Gray `#6E6258`, Porcelain `#FFFFFF`.
@immutable
class KColors extends ThemeExtension<KColors> {
  const KColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSecondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.structural,
    required this.primaryAction,
    required this.onPrimaryAction,
    required this.primaryActionPressed,
    required this.accentText,
    required this.selectedIndicator,
    required this.divider,
    required this.controlBorder,
    required this.focusRing,
    required this.scrim,
    required this.success,
    required this.successText,
    required this.successTint,
    required this.warning,
    required this.warningText,
    required this.warningTint,
    required this.danger,
    required this.dangerText,
    required this.dangerElevatedText,
    required this.dangerTint,
    required this.info,
    required this.infoText,
    required this.infoTint,
    required this.severityCritical,
    required this.severityMajor,
    required this.severityMinor,
    required this.severityCosmetic,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSecondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color structural;
  final Color primaryAction;
  final Color onPrimaryAction;
  final Color primaryActionPressed;
  final Color accentText;
  final Color selectedIndicator;
  final Color divider;
  final Color controlBorder;
  final Color focusRing;
  final Color scrim;
  final Color success;
  final Color successText;
  final Color successTint;
  final Color warning;
  final Color warningText;
  final Color warningTint;
  final Color danger;
  final Color dangerText;
  final Color dangerElevatedText;
  final Color dangerTint;
  final Color info;
  final Color infoText;
  final Color infoTint;
  final Color severityCritical;
  final Color severityMajor;
  final Color severityMinor;
  final Color severityCosmetic;

  static const Color transparent = Color(0x00000000);

  static const light = KColors(
    background: Color(0xFFF4F0E8),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceSecondary: Color(0xFFEAE3D8),
    textPrimary: Color(0xFF302B28),
    textSecondary: Color(0xFF6E6258),
    structural: Color(0xFF302B28),
    primaryAction: Color(0xFFA65F3F),
    onPrimaryAction: Color(0xFFFFFFFF),
    primaryActionPressed: Color(0xFF8E4F33),
    accentText: Color(0xFF9B5638),
    selectedIndicator: Color(0xFFA65F3F),
    divider: Color(0xFFD8CFC2),
    controlBorder: Color(0xFF8F8274),
    focusRing: Color(0xFFA65F3F),
    scrim: Color(0x7A302B28),
    success: Color(0xFF16A34A),
    successText: Color(0xFF147A3A),
    successTint: Color(0xFFF0F9F3),
    warning: Color(0xFFD97706),
    warningText: Color(0xFFA3480A),
    warningTint: Color(0xFFFDF5EC),
    danger: Color(0xFFDC2626),
    dangerText: Color(0xFFB91C1C),
    dangerElevatedText: Color(0xFFB91C1C),
    dangerTint: Color(0xFFFBE9E9),
    info: Color(0xFF2563EB),
    infoText: Color(0xFF1D4ED8),
    infoTint: Color(0xFFE8EFFC),
    severityCritical: Color(0xFFB91C1C),
    severityMajor: Color(0xFFC2410C),
    severityMinor: Color(0xFFA3480A),
    severityCosmetic: Color(0xFF475569),
  );

  static const dark = KColors(
    background: Color(0xFF211F1D),
    surface: Color(0xFF2D2926),
    surfaceElevated: Color(0xFF39332F),
    surfaceSecondary: Color(0xFF26231F),
    textPrimary: Color(0xFFF4F0E8),
    textSecondary: Color(0xFFC0B5A9),
    structural: Color(0xFFF4F0E8),
    primaryAction: Color(0xFFD08A66),
    onPrimaryAction: Color(0xFF211F1D),
    primaryActionPressed: Color(0xFFDB9C7C),
    accentText: Color(0xFFD08A66),
    selectedIndicator: Color(0xFFD08A66),
    divider: Color(0xFF514840),
    controlBorder: Color(0xFF83766A),
    focusRing: Color(0xFFD08A66),
    scrim: Color(0x99000000),
    success: Color(0xFF4ADE80),
    successText: Color(0xFF4ADE80),
    successTint: Color(0xFF1D2D22),
    warning: Color(0xFFFBBF24),
    warningText: Color(0xFFFBBF24),
    warningTint: Color(0xFF33291A),
    danger: Color(0xFFF87171),
    dangerText: Color(0xFFF87171),
    dangerElevatedText: Color(0xFFFCA5A5),
    dangerTint: Color(0xFF382222),
    info: Color(0xFF60A5FA),
    infoText: Color(0xFF60A5FA),
    infoTint: Color(0xFF1E2938),
    severityCritical: Color(0xFFF87171),
    severityMajor: Color(0xFFFB923C),
    severityMinor: Color(0xFFFBBF24),
    severityCosmetic: Color(0xFF94A3B8),
  );

  @override
  KColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSecondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? structural,
    Color? primaryAction,
    Color? onPrimaryAction,
    Color? primaryActionPressed,
    Color? accentText,
    Color? selectedIndicator,
    Color? divider,
    Color? controlBorder,
    Color? focusRing,
    Color? scrim,
    Color? success,
    Color? successText,
    Color? successTint,
    Color? warning,
    Color? warningText,
    Color? warningTint,
    Color? danger,
    Color? dangerText,
    Color? dangerElevatedText,
    Color? dangerTint,
    Color? info,
    Color? infoText,
    Color? infoTint,
    Color? severityCritical,
    Color? severityMajor,
    Color? severityMinor,
    Color? severityCosmetic,
  }) {
    return KColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      structural: structural ?? this.structural,
      primaryAction: primaryAction ?? this.primaryAction,
      onPrimaryAction: onPrimaryAction ?? this.onPrimaryAction,
      primaryActionPressed: primaryActionPressed ?? this.primaryActionPressed,
      accentText: accentText ?? this.accentText,
      selectedIndicator: selectedIndicator ?? this.selectedIndicator,
      divider: divider ?? this.divider,
      controlBorder: controlBorder ?? this.controlBorder,
      focusRing: focusRing ?? this.focusRing,
      scrim: scrim ?? this.scrim,
      success: success ?? this.success,
      successText: successText ?? this.successText,
      successTint: successTint ?? this.successTint,
      warning: warning ?? this.warning,
      warningText: warningText ?? this.warningText,
      warningTint: warningTint ?? this.warningTint,
      danger: danger ?? this.danger,
      dangerText: dangerText ?? this.dangerText,
      dangerElevatedText: dangerElevatedText ?? this.dangerElevatedText,
      dangerTint: dangerTint ?? this.dangerTint,
      info: info ?? this.info,
      infoText: infoText ?? this.infoText,
      infoTint: infoTint ?? this.infoTint,
      severityCritical: severityCritical ?? this.severityCritical,
      severityMajor: severityMajor ?? this.severityMajor,
      severityMinor: severityMinor ?? this.severityMinor,
      severityCosmetic: severityCosmetic ?? this.severityCosmetic,
    );
  }

  @override
  KColors lerp(KColors? other, double t) {
    if (other is! KColors) return this;
    return KColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSecondary: Color.lerp(surfaceSecondary, other.surfaceSecondary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      structural: Color.lerp(structural, other.structural, t)!,
      primaryAction: Color.lerp(primaryAction, other.primaryAction, t)!,
      onPrimaryAction: Color.lerp(onPrimaryAction, other.onPrimaryAction, t)!,
      primaryActionPressed:
          Color.lerp(primaryActionPressed, other.primaryActionPressed, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      selectedIndicator:
          Color.lerp(selectedIndicator, other.selectedIndicator, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      success: Color.lerp(success, other.success, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      successTint: Color.lerp(successTint, other.successTint, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      warningTint: Color.lerp(warningTint, other.warningTint, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
      dangerElevatedText:
          Color.lerp(dangerElevatedText, other.dangerElevatedText, t)!,
      dangerTint: Color.lerp(dangerTint, other.dangerTint, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoText: Color.lerp(infoText, other.infoText, t)!,
      infoTint: Color.lerp(infoTint, other.infoTint, t)!,
      severityCritical: Color.lerp(severityCritical, other.severityCritical, t)!,
      severityMajor: Color.lerp(severityMajor, other.severityMajor, t)!,
      severityMinor: Color.lerp(severityMinor, other.severityMinor, t)!,
      severityCosmetic: Color.lerp(severityCosmetic, other.severityCosmetic, t)!,
    );
  }
}

extension KThemeX on BuildContext {
  KColors get kColors => Theme.of(this).extension<KColors>()!;
}
