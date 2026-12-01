import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/domain/app_failure.dart';
import '../core/domain/enums.dart';
import '../core/domain/view_state.dart';
import '../design_system/components/empty_state.dart';
import '../design_system/components/k_button.dart';
import '../design_system/components/k_list_row.dart';
import '../design_system/components/k_progress_ruler.dart';
import '../design_system/components/k_section.dart';
import '../design_system/components/k_state_view.dart';
import '../design_system/components/k_text_field.dart';
import '../design_system/components/k_title_block.dart';
import '../design_system/components/severity_badge.dart';
import '../design_system/components/status_chip.dart';
import '../design_system/components/sync_badge.dart';
import '../design_system/layout/window_size.dart';
import '../design_system/tokens/k_spacing.dart';

/// Dev-only component gallery showcasing all M0-04 foundations & states.
class ComponentGalleryPage extends StatefulWidget {
  const ComponentGalleryPage({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
    this.variantLabel = 'dev',
  });

  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final String variantLabel;

  @override
  State<ComponentGalleryPage> createState() => _ComponentGalleryPageState();
}

class _ComponentGalleryPageState extends State<ComponentGalleryPage> {
  final _noteController = TextEditingController();
  int _selectedStateIndex = 0;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  ViewState<String> get _previewState => switch (_selectedStateIndex) {
        0 => const Success('Unit A-1203 ready for inspection'),
        1 => const Loading(),
        2 => const Empty(),
        3 => const Offline(),
        4 => const Forbidden(),
        _ => const Failure(ServerFailure('7F3A')),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gallery (${widget.variantLabel})'),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Switch to light' : 'Switch to dark',
            icon: Icon(
              widget.isDarkMode ? LucideIcons.sun : LucideIcons.moon,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = gutterForWindowSize(windowSizeOf(constraints));
          return ListView(
            padding: EdgeInsets.symmetric(
              horizontal: gutter,
              vertical: KSpacing.s16,
            ),
            children: [
              const KTitleBlock(
                code: 'Unit A-1203',
                locationLine: 'Tower A, Floor 12',
                status: StatusChip(
                  label: 'In progress',
                  icon: LucideIcons.refreshCw,
                  tone: KStatusTone.info,
                ),
                ruler: KProgressRuler(
                  current: 34,
                  total: 52,
                  summaryLabel: '34 / 52 answered',
                  semanticsLabel: '34 of 52 checklist items answered',
                ),
              ),
              const SizedBox(height: KSpacing.s24),
              KSection(
                title: 'Kitchen',
                trailing: const SyncBadge(
                  state: SyncState.pending,
                  label: 'Waiting to sync',
                ),
                children: [
                  KListRow(
                    title: 'Hairline crack on bathroom wall tile, 30 cm',
                    supporting: 'Bathroom 1 · Reported by Andi',
                    trailing: const SeverityBadge(
                      severity: DefectSeverity.major,
                      label: 'Major',
                    ),
                    showChevron: true,
                    onTap: () {},
                  ),
                  KListRow(
                    title: 'Kitchen cabinet hinge alignment',
                    supporting: 'Kitchen · Verified by Sari',
                    trailing: const SeverityBadge(
                      severity: DefectSeverity.minor,
                      label: 'Minor',
                    ),
                    showChevron: true,
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: KSpacing.s24),
              KSection(
                title: 'Actions & inputs',
                children: [
                  Padding(
                    padding: const EdgeInsets.all(KSpacing.s16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KTextField(
                          label: 'Inspector note',
                          controller: _noteController,
                          hint: 'Describe the surface condition',
                          helperText: 'Visible on the unit inspection record',
                        ),
                        const SizedBox(height: KSpacing.s16),
                        Wrap(
                          spacing: KSpacing.s8,
                          runSpacing: KSpacing.s8,
                          children: [
                            KButton(
                              label: 'Submit inspection',
                              onPressed: () {},
                            ),
                            KButton(
                              label: 'Save draft',
                              variant: KButtonVariant.secondary,
                              onPressed: () {},
                            ),
                            KButton(
                              label: 'Cancel',
                              variant: KButtonVariant.tertiary,
                              onPressed: () {},
                            ),
                            KButton(
                              label: 'Discard draft',
                              variant: KButtonVariant.destructive,
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KSpacing.s24),
              KSection(
                title: 'Screen states',
                children: [
                  Padding(
                    padding: const EdgeInsets.all(KSpacing.s16),
                    child: Wrap(
                      spacing: KSpacing.s8,
                      runSpacing: KSpacing.s8,
                      children: [
                        for (final (idx, label) in const [
                          (0, 'Success'),
                          (1, 'Loading'),
                          (2, 'Empty'),
                          (3, 'Offline'),
                          (4, 'Forbidden'),
                          (5, 'Failure'),
                        ])
                          ChoiceChip(
                            label: Text(label),
                            selected: _selectedStateIndex == idx,
                            onSelected: (_) =>
                                setState(() => _selectedStateIndex = idx),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 220,
                    child: KStateView<String>(
                      state: _previewState,
                      onRetry: () {},
                      builder: (context, data) => EmptyState(
                        icon: LucideIcons.check,
                        headline: 'Ready',
                        message: data,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
