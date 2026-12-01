import 'package:flutter/material.dart';

import '../tokens/k_colors.dart';
import 'window_size.dart';

/// Two-pane layout on Expanded/Large (`>= 840 dp`), single-pane on Compact/Medium.
class ListDetailLayout extends StatelessWidget {
  const ListDetailLayout({
    super.key,
    required this.listPane,
    required this.detailPane,
    this.emptyDetail,
    this.hasSelection = false,
  });

  final Widget listPane;
  final Widget detailPane;
  final Widget? emptyDetail;
  final bool hasSelection;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = windowSizeOf(constraints);
        if (size == WindowSize.compact || size == WindowSize.medium) {
          return hasSelection ? detailPane : listPane;
        }

        final listWidth = size == WindowSize.large ? 400.0 : 360.0;
        return Row(
          children: [
            SizedBox(width: listWidth, child: listPane),
            VerticalDivider(width: 1, thickness: 1, color: colors.divider),
            Expanded(
              child: hasSelection
                  ? detailPane
                  : (emptyDetail ?? const SizedBox.shrink()),
            ),
          ],
        );
      },
    );
  }
}
