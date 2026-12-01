/// Route names for AVENOR Admin (`NAVIGATION_SPECIFICATION.md` §4).
abstract final class AdminRoutes {
  static const shell = '/admin';
  static const overview = '/admin/overview';
  static const projects = '/admin/projects';
  static const projectNew = '/admin/projects/new';
  static const projectEdit = '/admin/projects/:id/edit';
  static const projectDetail = '/admin/projects/:id';
  static const bulkUnits = '/admin/projects/:id/units/bulk';
  static const unitDetail = '/admin/units/:unitId';
  static const templates = '/admin/templates';
  static const templateDetail = '/admin/templates/:id';
  static const templatePreview = '/admin/templates/:id/preview';
  static const work = '/admin/work';
  static const inspectionSchedule = '/admin/inspections/schedule';
  static const inspectionReview = '/admin/inspections/:id';
  static const defects = '/admin/defects';
  static const defectsAssign = '/admin/defects/assign';
  static const defectDetail = '/admin/defects/:id';
  static const sla = '/admin/sla';
  static const members = '/admin/members';
  static const contractors = '/admin/contractors';
  static const projectSettings = '/admin/settings/project/:id';
  static const floorPlans = '/admin/floor-plans/:projectId';
  static const unitQr = '/admin/units/:unitId/qr';
  static const inbox = '/admin/inbox';
  static const more = '/admin/more';
}
