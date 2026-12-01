import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/enums.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/handover_models.dart';

/// Shared visual helpers for Handover screens in both Admin and Field.
abstract final class HandoverUiHelpers {
  static StatusChip statusChip(HandoverStatus status, {bool isId = false}) {
    final (label, icon, tone) = switch (status) {
      HandoverStatus.preparing => (
          isId ? 'Persiapan' : 'Preparing',
          LucideIcons.clipboardList,
          KStatusTone.neutral,
        ),
      HandoverStatus.eligible => (
          isId ? 'Memenuhi syarat' : 'Eligible',
          LucideIcons.checkCircle2,
          KStatusTone.info,
        ),
      HandoverStatus.inspectorApproved => (
          isId ? 'Disetujui inspektor' : 'Inspector approved',
          LucideIcons.badgeCheck,
          KStatusTone.info,
        ),
      HandoverStatus.pmApproved => (
          isId ? 'Disetujui PM' : 'PM approved',
          LucideIcons.fileClock,
          KStatusTone.info,
        ),
      HandoverStatus.ownerReview => (
          isId ? 'Tinjauan pemilik' : 'Owner review',
          LucideIcons.userCheck,
          KStatusTone.warning,
        ),
      HandoverStatus.accepted => (
          isId ? 'Diterima pemilik' : 'Accepted',
          LucideIcons.penTool,
          KStatusTone.success,
        ),
      HandoverStatus.ownerRejected => (
          isId ? 'Ditolak pemilik' : 'Owner rejected',
          LucideIcons.xCircle,
          KStatusTone.danger,
        ),
      HandoverStatus.completed => (
          isId ? 'Selesai' : 'Completed',
          LucideIcons.keyRound,
          KStatusTone.success,
        ),
      HandoverStatus.unknown => (
          isId ? 'Status tidak dikenal' : 'Unknown status',
          LucideIcons.helpCircle,
          KStatusTone.neutral,
        ),
    };
    return StatusChip(label: label, icon: icon, tone: tone);
  }

  static String eligibilityReasonText(String code, {bool isId = false}) {
    return switch (code) {
      'no_approved_inspection' => isId
          ? 'Belum ada inspeksi yang disetujui untuk unit ini.'
          : 'No approved inspection recorded for this unit yet.',
      'latest_inspection_not_approved' => isId
          ? 'Inspeksi terbaru belum disetujui oleh Project Manager.'
          : 'The latest inspection has not been approved by the Project Manager.',
      'blocking_defects_open' => isId
          ? 'Masih ada temuan dengan tingkat keparahan pemblokir yang belum selesai.'
          : 'Unresolved defects in blocking severities remain open.',
      'checklist_incomplete' => isId
          ? 'Daftar periksa serah terima belum lengkap.'
          : 'Handover checklist has incomplete items.',
      _ => code.replaceAll('_', ' '),
    };
  }

  static String roleLabel(String role, {bool isId = false}) {
    return switch (role) {
      'inspector' => isId ? 'Inspektor' : 'Inspector',
      'project_manager' => 'Project Manager',
      'owner' => isId ? 'Pemilik unit' : 'Unit Owner',
      _ => role,
    };
  }

  static String decisionLabel(String decision, {bool isId = false}) {
    return switch (decision) {
      'approved' => isId ? 'Disetujui' : 'Approved',
      'accepted' => isId ? 'Diterima' : 'Accepted',
      'rejected' => isId ? 'Ditolak' : 'Rejected',
      _ => decision,
    };
  }
}

/// Banner shown when server reset handover approvals due to lost eligibility.
class HandoverResetBanner extends StatelessWidget {
  const HandoverResetBanner({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KSpacing.s12),
      decoration: BoxDecoration(
        color: colors.warningTint,
        borderRadius: KRadii.smAll,
        border: Border.all(color: colors.warningText),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.alertTriangle,
            size: 18,
            color: colors.warningText,
          ),
          const SizedBox(width: KSpacing.s8),
          Expanded(
            child: Text(
              reason,
              style: type.body.copyWith(color: colors.warningText),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared eligibility section listing pass status or each blocking rule.
class HandoverEligibilitySection extends StatelessWidget {
  const HandoverEligibilitySection({
    super.key,
    required this.eligibility,
    this.onReasonTap,
  });

  final HandoverEligibility eligibility;
  final void Function(String reasonCode)? onReasonTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return KSection(
      title: isId ? 'Kelayakan serah terima' : 'Handover eligibility',
      trailing: StatusChip(
        label: eligibility.passed
            ? (isId ? 'Memenuhi syarat' : 'Eligible')
            : (isId ? 'Terblokir' : 'Blocked'),
        icon: eligibility.passed
            ? LucideIcons.checkCircle2
            : LucideIcons.alertCircle,
        tone: eligibility.passed ? KStatusTone.success : KStatusTone.danger,
      ),
      children: [
        if (eligibility.passed)
          KListRow(
            title: isId
                ? 'Semua syarat serah terima terpenuhi'
                : 'All handover eligibility rules passed',
            supporting: isId
                ? 'Inspeksi terbaru disetujui, tidak ada temuan pemblokir, dan daftar periksa selesai.'
                : 'Latest inspection approved, no blocking defects open, and checklist complete.',
            leading: Icon(
              LucideIcons.shieldCheck,
              color: colors.successText,
            ),
          )
        else
          for (final reason in eligibility.reasons)
            KListRow(
              key: ValueKey('elig_$reason'),
              title: HandoverUiHelpers.eligibilityReasonText(
                reason,
                isId: isId,
              ),
              leading: Icon(
                LucideIcons.xCircle,
                color: colors.dangerText,
              ),
              trailing: onReasonTap != null
                  ? Icon(
                      LucideIcons.chevronRight,
                      color: colors.textSecondary,
                    )
                  : null,
              onTap: onReasonTap != null ? () => onReasonTap!(reason) : null,
            ),
      ],
    );
  }
}

/// Shared approvals timeline section showing Inspector, PM, and Owner decisions.
class HandoverApprovalsSection extends StatelessWidget {
  const HandoverApprovalsSection({
    super.key,
    required this.approvals,
  });

  final List<HandoverApproval> approvals;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return KSection(
      title: isId ? 'Riwayat persetujuan' : 'Approvals',
      children: [
        if (approvals.isEmpty)
          KListRow(
            title: isId ? 'Belum ada persetujuan' : 'No approvals recorded yet',
            supporting: isId
                ? 'Urutan persetujuan: Inspektor → PM → Pemilik unit.'
                : 'Approval order: Inspector → PM → Unit Owner.',
            leading: Icon(LucideIcons.clock, color: colors.textSecondary),
          )
        else
          for (final a in approvals)
            KListRow(
              key: ValueKey('approval_${a.id}'),
              title:
                  '${HandoverUiHelpers.roleLabel(a.approverRole, isId: isId)} · ${HandoverUiHelpers.decisionLabel(a.decision, isId: isId)}',
              supporting: [
                if (a.signedAt != null && a.signedAt!.isNotEmpty)
                  '${isId ? "Ditandatangani" : "Signed"} ${a.signedAt}'
                else if (a.createdAt.isNotEmpty)
                  a.createdAt,
                if (a.reason != null && a.reason!.isNotEmpty) a.reason!,
                if (a.isInvalidated)
                  isId ? 'Dibatalkan (kelayakan berubah)' : 'Invalidated',
              ].join(' — '),
              leading: Icon(
                a.isInvalidated
                    ? LucideIcons.rotateCcw
                    : (a.decision == 'rejected'
                        ? LucideIcons.xCircle
                        : LucideIcons.badgeCheck),
                color: a.isInvalidated
                    ? colors.warningText
                    : (a.decision == 'rejected'
                        ? colors.dangerText
                        : colors.successText),
              ),
              trailing: a.isInvalidated
                  ? StatusChip(
                      label: isId ? 'Direset' : 'Reset',
                      icon: LucideIcons.rotateCcw,
                      tone: KStatusTone.warning,
                    )
                  : null,
            ),
      ],
    );
  }
}
