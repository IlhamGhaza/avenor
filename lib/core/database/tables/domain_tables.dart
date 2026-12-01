import 'package:drift/drift.dart';

class CachedProjects extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get address => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get settingsJson => text().withDefault(const Constant('{}'))();
  IntColumn get serverVersion => integer().withDefault(const Constant(1))();
  IntColumn get updatedAtServer => integer().nullable()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedBuildings extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get serverVersion => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedFloors extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get buildingId => text()();
  TextColumn get label => text()();
  IntColumn get levelIndex => integer().withDefault(const Constant(0))();
  IntColumn get serverVersion => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedUnits extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get buildingId => text().nullable()();
  TextColumn get floorId => text().nullable()();
  TextColumn get unitTypeId => text().nullable()();
  TextColumn get code => text()();
  TextColumn get buildingName => text().nullable()();
  TextColumn get floorLabel => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get handoverStatus => text().nullable()();
  IntColumn get serverVersion => integer().withDefault(const Constant(1))();
  IntColumn get updatedAtServer => integer().nullable()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedRooms extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get unitId => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedTemplateVersions extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get templateId => text()();
  TextColumn get name => text()();
  IntColumn get versionNumber => integer().withDefault(const Constant(1))();
  TextColumn get treeJson => text()();
  IntColumn get cachedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalInspections extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get unitId => text()();
  TextColumn get unitCode => text().nullable()();
  TextColumn get buildingName => text().nullable()();
  TextColumn get floorLabel => text().nullable()();
  TextColumn get templateVersionId => text()();
  TextColumn get inspectorId => text().nullable()();
  TextColumn get inspectionType => text().withDefault(const Constant('initial'))();
  TextColumn get parentInspectionId => text().nullable()();
  TextColumn get status => text()();
  TextColumn get scheduledFor => text().nullable()();
  TextColumn get startedAt => text().nullable()();
  TextColumn get submittedAt => text().nullable()();
  TextColumn get returnedReason => text().nullable()();
  IntColumn get serverVersion => integer().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();
  IntColumn get updatedAtLocal => integer()();
  IntColumn get updatedAtServer => integer().nullable()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalChecklistResponses extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get inspectionId => text()();
  TextColumn get checklistItemId => text()();
  TextColumn get valueJson => text()();
  TextColumn get note => text().nullable()();
  TextColumn get answeredAtClient => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('local_only'))();
  IntColumn get updatedAtLocal => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalDefects extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get unitId => text()();
  TextColumn get unitCode => text().nullable()();
  TextColumn get inspectionId => text().nullable()();
  TextColumn get roomId => text().nullable()();
  TextColumn get roomName => text().nullable()();
  TextColumn get checklistItemId => text().nullable()();
  TextColumn get code => text().nullable()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get category => text()();
  TextColumn get severity => text()();
  TextColumn get status => text()();
  BoolColumn get ownerVisible => boolean().withDefault(const Constant(true))();
  TextColumn get assigneeCompanyId => text().nullable()();
  TextColumn get assigneeCompanyName => text().nullable()();
  TextColumn get technicianUserId => text().nullable()();
  TextColumn get deadlineAt => text().nullable()();
  IntColumn get escalationLevel => integer().withDefault(const Constant(0))();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  TextColumn get reportedAtClient => text().nullable()();
  IntColumn get serverVersion => integer().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();
  IntColumn get updatedAtLocal => integer()();
  IntColumn get updatedAtServer => integer().nullable()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalEvidence extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get defectId => text().nullable()();
  TextColumn get inspectionId => text().nullable()();
  TextColumn get checklistItemId => text().nullable()();
  TextColumn get kind => text()();
  TextColumn get localPath => text().nullable()();
  TextColumn get thumbUrl => text().nullable()();
  TextColumn get displayUrl => text().nullable()();
  TextColumn get sha256 => text().nullable()();
  TextColumn get deviceCapturedAt => text().nullable()();
  TextColumn get serverReceivedAt => text().nullable()();
  RealColumn get gpsLat => real().nullable()();
  RealColumn get gpsLng => real().nullable()();
  RealColumn get gpsAccuracyMeters => real().nullable()();
  TextColumn get deviceModel => text().nullable()();
  TextColumn get annotationsJson => text().nullable()();
  IntColumn get annotationsVersion => integer().withDefault(const Constant(0))();
  TextColumn get voidedAt => text().nullable()();
  TextColumn get voidReason => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  IntColumn get updatedAtLocal => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedFloorPlans extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get unitTypeId => text().nullable()();
  TextColumn get floorId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get thumbUrl => text().nullable()();
  TextColumn get displayUrl => text().nullable()();
  TextColumn get localPath => text().nullable()();
  IntColumn get updatedAtServer => integer().nullable()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalDefectMarkers extends Table {
  TextColumn get defectId => text()();
  TextColumn get floorPlanId => text()();
  RealColumn get x => real()();
  RealColumn get y => real()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();
  IntColumn get updatedAtLocal => integer()();

  @override
  Set<Column> get primaryKey => {defectId};
}

class LocalDefectComments extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get projectId => text()();
  TextColumn get defectId => text()();
  TextColumn get authorId => text().nullable()();
  TextColumn get authorName => text()();
  TextColumn get body => text()();
  TextColumn get mentionsJson => text().withDefault(const Constant('[]'))();
  BoolColumn get internal => boolean().withDefault(const Constant(false))();
  TextColumn get createdAtIso => text()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();
  IntColumn get updatedAtLocal => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedNotifications extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get type => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get resourceType => text().nullable()();
  TextColumn get resourceId => text().nullable()();
  TextColumn get readAt => text().nullable()();
  TextColumn get createdAtIso => text()();
  IntColumn get updatedAtLocal => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
