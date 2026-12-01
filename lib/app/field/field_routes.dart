/// Route names for AVENOR Field (`NAVIGATION_SPECIFICATION.md` §3).
abstract final class FieldRoutes {
  static const shell = '/field';
  static const today = '/field/today';
  static const units = '/field/units';
  static const unitDetail = '/field/units/:unitId';
  static const inspectionOverview = '/field/inspections/:id';
  static const inspectionChecklist = '/field/inspections/:id/checklist';
  static const inspectionReview = '/field/inspections/:id/review';
  static const defectNew = '/field/defects/new';
  static const defectDetail = '/field/defects/:id';
  static const defectCompare = '/field/defects/:id/compare';
  static const verifyQueue = '/field/verify';
  static const repairTasks = '/field/tasks';
  static const repairTask = '/field/tasks/:defectId';
  static const repairSubmit = '/field/tasks/:defectId/submit';
  static const ownerMyUnit = '/field/my-unit';
  static const ownerDefects = '/field/my-unit/defects';
  static const evidenceCapture = '/field/evidence/capture';
  static const evidenceViewer = '/field/evidence/:id';
  static const floorPlan = '/field/floor-plans/:planId';
  static const qrScan = '/field/qr-scan';
  static const inbox = '/field/inbox';
  static const syncCenter = '/field/sync';
  static const syncConflict = '/field/sync/conflicts/:opId';
  static const more = '/field/more';
}
