/// Realistic Indonesian residential QA fixtures (`TESTING_STRATEGY.md` §4).
abstract final class AvenorFixtures {
  static const organizationId = '01937c00-0000-7000-8000-000000000001';
  static const projectId = '01937c00-0000-7000-8000-000000000010';
  static const unitId = '01937c00-0000-7000-8000-000000000100';
  static const inspectionId = '01937c00-0000-7000-8000-000000000200';
  static const defectId = '01937c00-0000-7000-8000-000000000300';

  static Map<String, Object?> meResponse({String role = 'inspector'}) => {
        'data': {
          'user': {
            'id': '01937c00-0000-7000-8000-000000000002',
            'name': 'Andi Pratama',
            'email': 'inspector1@avenor.test',
            'language': 'id',
          },
          'organizations': [
            {
              'id': organizationId,
              'name': 'PT Griya Cendana Properti',
              'role': role,
            },
          ],
          'permissions': role == 'inspector'
              ? ['inspection.execute', 'defect.create', 'defect.verify']
              : ['project.manage', 'inspection.review', 'defect.assign'],
        },
        'meta': {'request_id': 'fake-req-me'},
      };

  static Map<String, Object?> syncChanges({String? cursor}) => {
        'data': {
          'cursor': '2026-12-01T00:00:00Z#1',
          'has_more': false,
          'upserts': [
            {
              'entity_type': 'unit',
              'id': unitId,
              'project_id': projectId,
              'code': 'A-1203',
              'building': 'Tower A',
              'floor': 'Floor 12',
              'server_version': 1,
            },
            {
              'entity_type': 'defect',
              'id': defectId,
              'project_id': projectId,
              'unit_id': unitId,
              'code': 'DEF-A1203-01',
              'title': 'Retak rambut pada keramik dinding kamar mandi',
              'room': 'Kamar mandi 1',
              'severity': 'major',
              'status': 'assigned',
              'contractor_company': 'PT Karya Bangun',
              'server_version': 1,
            },
          ],
          'tombstones': <Object?>[],
        },
        'meta': {
          'request_id': 'fake-req-sync',
          'next_cursor': '2026-12-01T00:00:00Z#1',
          'has_more': false,
        },
      };
}
