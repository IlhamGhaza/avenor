import 'package:flutter/material.dart';

/// 8-pt spacing scale (`DESIGN_SYSTEM.md` §6).
abstract final class KSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;
}

/// Restrained corner radii (`DESIGN_SYSTEM.md` §6).
abstract final class KRadii {
  static const double xs = 8;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 16;
  static const double full = 999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgTop = BorderRadius.vertical(
    top: Radius.circular(lg),
  );
}

/// Component height & touch target constants (`DESIGN_SYSTEM.md` §6).
abstract final class KHeights {
  static const double touchMin = 48;
  static const double buttonCompact = 48;
  static const double buttonPrimary = 52;
  static const double input = 56;
  static const double listRowMin = 56;
  static const double answerControl = 52;
}

/// Motion durations and curves (`DESIGN_SYSTEM.md` §7).
abstract final class KMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 200);
  static const Duration exit = Duration(milliseconds: 150);
  static const Duration emphasis = Duration(milliseconds: 320);

  static const Curve fastCurve = Curves.easeOut;
  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeIn;
  static const Curve emphasisCurve = Curves.easeOutCubic;

  /// Returns [Duration.zero] when the platform requests reduced motion.
  static Duration resolve(BuildContext context, Duration normal) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;
  }
}
