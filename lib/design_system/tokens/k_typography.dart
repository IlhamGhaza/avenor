import 'package:flutter/material.dart';

/// AVENOR typography scale (`DESIGN_SYSTEM.md` §5).
///
/// Uses bundled Inter (400/500/600/700). Tabular figures are enabled on
/// [metric] and via [TextStyleTabularX.tabular] for codes, counts, and timers.
@immutable
class KTypography extends ThemeExtension<KTypography> {
  const KTypography({
    required this.display,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.bodyLarge,
    required this.body,
    required this.label,
    required this.caption,
    required this.metric,
  });

  static const fontFamily = 'Inter';

  final TextStyle display;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle h3;
  final TextStyle bodyLarge;
  final TextStyle body;
  final TextStyle label;
  final TextStyle caption;
  final TextStyle metric;

  factory KTypography.fromColors(Color primary, Color secondary) {
    TextStyle style(
      double size,
      double height,
      FontWeight weight,
      double tracking, {
      Color? color,
      List<FontFeature>? fontFeatures,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        letterSpacing: tracking,
        color: color ?? primary,
        fontFeatures: fontFeatures,
      );
    }

    return KTypography(
      display: style(32, 40, FontWeight.w700, -0.5),
      h1: style(24, 32, FontWeight.w700, -0.3),
      h2: style(20, 28, FontWeight.w600, -0.2),
      h3: style(18, 26, FontWeight.w600, -0.1),
      bodyLarge: style(16, 24, FontWeight.w400, 0),
      body: style(14, 20, FontWeight.w400, 0),
      label: style(14, 20, FontWeight.w500, 0.1),
      caption: style(12, 16, FontWeight.w400, 0.1, color: secondary),
      metric: style(
        28,
        32,
        FontWeight.w600,
        -0.3,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }

  @override
  KTypography copyWith({
    TextStyle? display,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? h3,
    TextStyle? bodyLarge,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? metric,
  }) {
    return KTypography(
      display: display ?? this.display,
      h1: h1 ?? this.h1,
      h2: h2 ?? this.h2,
      h3: h3 ?? this.h3,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      body: body ?? this.body,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      metric: metric ?? this.metric,
    );
  }

  @override
  KTypography lerp(KTypography? other, double t) {
    if (other is! KTypography) return this;
    return KTypography(
      display: TextStyle.lerp(display, other.display, t)!,
      h1: TextStyle.lerp(h1, other.h1, t)!,
      h2: TextStyle.lerp(h2, other.h2, t)!,
      h3: TextStyle.lerp(h3, other.h3, t)!,
      bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      metric: TextStyle.lerp(metric, other.metric, t)!,
    );
  }
}

extension KTypographyContextX on BuildContext {
  KTypography get kType => Theme.of(this).extension<KTypography>()!;
}

extension TextStyleTabularX on TextStyle {
  TextStyle get tabular => copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
