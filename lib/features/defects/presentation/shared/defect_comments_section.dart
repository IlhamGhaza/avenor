import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/enums.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/components/sync_badge.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/defect_models.dart';

/// Mentionable project member descriptor for `@mentions` (`FR-DEF-06`, `M2-11`).
final class MentionCandidate {
  const MentionCandidate({required this.id, required this.name});

  final String id;
  final String name;
}

/// Reusable Defect Comments + `@mentions` section (`FR-DEF-06`, `M2-11`).
class DefectCommentsSection extends StatefulWidget {
  const DefectCommentsSection({
    super.key,
    required this.comments,
    required this.onSubmit,
    this.canPost = true,
    this.allowInternalToggle = false,
    this.mentionCandidates = const [],
  });

  final List<DefectComment> comments;
  final Future<void> Function(
    String body,
    List<String> mentions,
    bool internal,
  ) onSubmit;
  final bool canPost;
  final bool allowInternalToggle;
  final List<MentionCandidate> mentionCandidates;

  @override
  State<DefectCommentsSection> createState() => _DefectCommentsSectionState();
}

class _DefectCommentsSectionState extends State<DefectCommentsSection> {
  final _ctrl = TextEditingController();
  final _selectedMentions = <String>[];
  bool _internal = false;
  bool _submitting = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _insertMention(MentionCandidate candidate) {
    final current = _ctrl.text;
    final prefix = current.isEmpty || current.endsWith(' ') ? '' : ' ';
    _ctrl.text = '$current$prefix@${candidate.name} ';
    _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
    if (!_selectedMentions.contains(candidate.id)) {
      setState(() => _selectedMentions.add(candidate.id));
    }
  }

  Future<void> _send() async {
    final body = _ctrl.text.trim();
    if (body.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    try {
      await widget.onSubmit(
        body,
        List<String>.of(_selectedMentions),
        _internal,
      );
      _ctrl.clear();
      _selectedMentions.clear();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return KSection(
      title: 'Comments (${widget.comments.length})',
      children: [
        if (widget.comments.isEmpty)
          Padding(
            padding: const EdgeInsets.all(KSpacing.s16),
            child: Text(
              'No comments yet.',
              style: type.body.copyWith(color: colors.textSecondary),
            ),
          )
        else
          for (final comment in widget.comments)
            Padding(
              padding: const EdgeInsets.all(KSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          comment.authorName,
                          style: type.label.copyWith(color: colors.textPrimary),
                        ),
                      ),
                      if (comment.internal)
                        Padding(
                          padding: const EdgeInsets.only(right: KSpacing.s8),
                          child: Text(
                            'Internal',
                            style: type.caption
                                .copyWith(color: colors.warningText),
                          ),
                        ),
                      if (comment.syncStatus != 'synced')
                        const SyncBadge(
                          state: SyncState.pending,
                          label: 'Waiting',
                        ),
                    ],
                  ),
                  const SizedBox(height: KSpacing.s4),
                  Text(
                    comment.body,
                    style: type.body.copyWith(color: colors.textPrimary),
                  ),
                  if (comment.createdAt != null) ...[
                    const SizedBox(height: KSpacing.s4),
                    Text(
                      comment.createdAt!,
                      style: type.caption.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
        if (widget.canPost)
          Padding(
            padding: const EdgeInsets.all(KSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.mentionCandidates.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final m in widget.mentionCandidates) ...[
                          ActionChip(
                            label: Text('@${m.name}'),
                            onPressed: () => _insertMention(m),
                          ),
                          const SizedBox(width: KSpacing.s8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: KSpacing.s8),
                ],
                KTextField(
                  controller: _ctrl,
                  label: 'Add comment',
                  hint: 'Write an update or @mention a project member',
                  maxLines: 3,
                ),
                if (widget.allowInternalToggle) ...[
                  const SizedBox(height: KSpacing.s8),
                  CheckboxListTile(
                    value: _internal,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Internal note (hidden from unit owner)',
                      style: type.body.copyWith(color: colors.textPrimary),
                    ),
                    onChanged: (v) => setState(() => _internal = v ?? false),
                  ),
                ],
                const SizedBox(height: KSpacing.s12),
                KButton(
                  label: 'Post comment',
                  icon: LucideIcons.send,
                  variant: KButtonVariant.secondary,
                  isLoading: _submitting,
                  onPressed: _send,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
