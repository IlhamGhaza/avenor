import '../../../../core/domain/result.dart';
import '../entities/handover_models.dart';

/// Repository contract for digital handover (`M3-01`..`M3-04`).
/// All transitions are online-only (`A-09`, `BR-HND-04`).
abstract interface class HandoverRepository {
  Future<Result<Handover>> getUnitHandover(String unitId);

  Future<Result<Handover>> openHandover({
    required String unitId,
    required String id,
    required List<HandoverChecklistItem> checklist,
  });

  Future<Result<Handover>> updateChecklistItem({
    required String handoverId,
    required String itemKey,
    required bool done,
    String note = '',
  });

  Future<Result<Handover>> transitionHandover({
    required String handoverId,
    required String action,
    required HandoverStatus expectedStatus,
    String? documentVersionId,
    String? signaturePngBase64,
    String? reason,
  });
}
