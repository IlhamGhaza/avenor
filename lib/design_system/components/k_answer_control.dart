import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

enum ChecklistAnswer { pass, fail, na }

/// One-tap Pass / Fail / N/A control for checklist items (`DESIGN_SYSTEM.md` §6).
///
/// Touch targets ≥ 48×48 dp, 52 dp height, icon + label (never color alone).
class KAnswerControl extends StatelessWidget {
  const KAnswerControl({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
    this.passLabel = 'Pass',
    this.failLabel = 'Fail',
    this.naLabel = 'N/A',
  });

  final ChecklistAnswer? selected;
  final ValueChanged<ChecklistAnswer> onChanged;
  final bool enabled;
  final String passLabel;
  final String failLabel;
  final String naLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _AnswerButton(
            label: passLabel,
            icon: LucideIcons.check,
            isSelected: selected == ChecklistAnswer.pass,
            tone: _Tone.success,
            enabled: enabled,
            onTap: () => onChanged(ChecklistAnswer.pass),
          ),
        ),
        const SizedBox(width: KSpacing.s8),
        Expanded(
          child: _AnswerButton(
            label: failLabel,
            icon: LucideIcons.x,
            isSelected: selected == ChecklistAnswer.fail,
            tone: _Tone.danger,
            enabled: enabled,
            onTap: () => onChanged(ChecklistAnswer.fail),
          ),
        ),
        const SizedBox(width: KSpacing.s8),
        Expanded(
          child: _AnswerButton(
            label: naLabel,
            icon: LucideIcons.minus,
            isSelected: selected == ChecklistAnswer.na,
            tone: _Tone.neutral,
            enabled: enabled,
            onTap: () => onChanged(ChecklistAnswer.na),
          ),
        ),
      ],
    );
  }
}

enum _Tone { success, danger, neutral }

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.tone,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final _Tone tone;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    final (fg, bg, border) = switch ((isSelected, tone)) {
      (true, _Tone.success) => (
          colors.onPrimaryAction,
          colors.successText,
          colors.successText,
        ),
      (true, _Tone.danger) => (
          colors.onPrimaryAction,
          colors.dangerText,
          colors.dangerText,
        ),
      (true, _Tone.neutral) => (
          colors.onPrimaryAction,
          colors.structural,
          colors.structural,
        ),
      (false, _) => (
          colors.textPrimary,
          colors.surface,
          colors.controlBorder,
        ),
    };

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: enabled,
      label: label,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: KRadii.smAll,
          side: BorderSide(color: border),
        ),
        child: InkWell(
          borderRadius: KRadii.smAll,
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KSpacing.s8,
                vertical: KSpacing.s12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(child: Icon(icon, size: 16, color: fg)),
                  const SizedBox(width: KSpacing.s4),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.label.copyWith(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
