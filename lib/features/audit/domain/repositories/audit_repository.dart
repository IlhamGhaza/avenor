import '../../../../core/domain/result.dart';
import '../entities/audit_models.dart';

abstract interface class AuditRepository {
  Future<Result<AuditPageResult>> listProjectAudit(
    String projectId, {
    String? actorUserId,
    String? resourceType,
    String? action,
    String? cursor,
    int limit = 50,
  });
}
