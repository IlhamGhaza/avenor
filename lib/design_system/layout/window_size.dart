import 'package:flutter/widgets.dart';

import '../tokens/k_spacing.dart';

/// Material 3 window size classes (`RESPONSIVE_LAYOUT.md` §1).
enum WindowSize { compact, medium, expanded, large }

WindowSize windowSizeOf(BoxConstraints constraints) =>
    switch (constraints.maxWidth) {
      < 600 => WindowSize.compact,
      < 840 => WindowSize.medium,
      < 1200 => WindowSize.expanded,
      _ => WindowSize.large,
    };

double gutterForWindowSize(WindowSize size) => switch (size) {
      WindowSize.compact => KSpacing.s16,
      WindowSize.medium || WindowSize.expanded => KSpacing.s24,
      WindowSize.large => KSpacing.s32,
    };

/// Picks a responsive value by [WindowSize] without `if` chains in screens.
final class ResponsiveValue<T> {
  const ResponsiveValue({
    required this.compact,
    this.medium,
    this.expanded,
    this.large,
  });

  final T compact;
  final T? medium;
  final T? expanded;
  final T? large;

  T resolve(WindowSize size) => switch (size) {
        WindowSize.compact => compact,
        WindowSize.medium => medium ?? compact,
        WindowSize.expanded => expanded ?? medium ?? compact,
        WindowSize.large => large ?? expanded ?? medium ?? compact,
      };
}
