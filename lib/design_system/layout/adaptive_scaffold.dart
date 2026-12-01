import 'package:flutter/material.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import 'window_size.dart';

/// Navigation item for [AdaptiveScaffold].
final class AdaptiveDestination {
  const AdaptiveDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Switches between bottom bar (Compact) and navigation rail (Medium+ or
/// short landscape height < 480 dp) per `RESPONSIVE_LAYOUT.md` §1.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.banner,
  });

  final List<AdaptiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = windowSizeOf(constraints);
        final useRail = size != WindowSize.compact || constraints.maxHeight < 480;

        if (!useRail) {
          return Scaffold(
            appBar: appBar,
            floatingActionButton: floatingActionButton,
            body: Column(
              children: [
                if (banner != null) banner!,
                Expanded(child: body),
              ],
            ),
            bottomNavigationBar: destinations.isEmpty
                ? null
                : NavigationBar(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                    backgroundColor: colors.surface,
                    indicatorColor: colors.primaryAction.withValues(alpha: 0.14),
                    indicatorShape: const RoundedRectangleBorder(
                      borderRadius: KRadii.xsAll,
                    ),
                    destinations: [
                      for (final d in destinations)
                        NavigationDestination(
                          icon: Icon(d.icon, color: colors.structural),
                          selectedIcon: Icon(
                            d.selectedIcon,
                            color: colors.selectedIndicator,
                          ),
                          label: d.label,
                        ),
                    ],
                  ),
          );
        }

        return Scaffold(
          appBar: appBar,
          floatingActionButton: floatingActionButton,
          body: Row(
            children: [
              if (destinations.isNotEmpty)
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                  extended: size == WindowSize.large,
                  backgroundColor: colors.surface,
                  indicatorColor: colors.primaryAction.withValues(alpha: 0.14),
                  indicatorShape: const RoundedRectangleBorder(
                    borderRadius: KRadii.xsAll,
                  ),
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: Icon(d.icon, color: colors.structural),
                        selectedIcon: Icon(
                          d.selectedIcon,
                          color: colors.selectedIndicator,
                        ),
                        label: Text(d.label),
                      ),
                  ],
                ),
              if (destinations.isNotEmpty)
                VerticalDivider(width: 1, thickness: 1, color: colors.divider),
              Expanded(
                child: Column(
                  children: [
                    if (banner != null) banner!,
                    Expanded(child: body),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
