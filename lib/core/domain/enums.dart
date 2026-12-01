/// Local-first synchronization status for records (`DESIGN_SYSTEM.md` §3).
enum SyncState {
  localOnly,
  pending,
  syncing,
  synced,
  failed,
  conflict,
}

/// Defect severity levels (`DESIGN_SYSTEM.md` §2.3).
enum DefectSeverity {
  critical,
  major,
  minor,
  cosmetic,
}

/// Generic status tone for `StatusChip`.
enum KStatusTone {
  success,
  warning,
  danger,
  info,
  neutral,
}
