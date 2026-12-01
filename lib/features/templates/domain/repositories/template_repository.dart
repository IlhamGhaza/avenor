import '../../../../core/domain/result.dart';
import '../entities/template_models.dart';

abstract interface class TemplateRepository {
  Future<Result<List<InspectionTemplate>>> listTemplates({
    String scope = 'org',
    String? projectId,
  });
  Future<Result<InspectionTemplate>> getTemplate(String templateId);
  Future<Result<InspectionTemplate>> createTemplate({
    required String id,
    required String name,
    String? projectId,
    required List<TemplateCategory> categories,
  });
  Future<Result<InspectionTemplate>> updateTemplate({
    required String templateId,
    required int expectedVersion,
    required String name,
    required List<TemplateCategory> categories,
  });
  Future<Result<TemplateVersion>> publishTemplate(String templateId);
  Future<Result<InspectionTemplate>> copyToProject({
    required String templateId,
    required String newId,
    required String projectId,
  });
  Future<Result<TemplateVersion>> getTemplateVersion(String templateVersionId);
}
