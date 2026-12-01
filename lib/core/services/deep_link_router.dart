import '../config/app_config.dart';

/// Result of resolving a deep link or push notification payload
/// (`NAVIGATION_SPECIFICATION.md` §7, `M2-08`).
sealed class DeepLinkDecision {
  const DeepLinkDecision();
}

final class OpenRouteDecision extends DeepLinkDecision {
  const OpenRouteDecision(this.route);
  final String route;
}

final class SwitchOrgRequiredDecision extends DeepLinkDecision {
  const SwitchOrgRequiredDecision({
    required this.organizationId,
    required this.targetRoute,
  });

  final String organizationId;
  final String targetRoute;
}

final class OpenInboxFallbackDecision extends DeepLinkDecision {
  const OpenInboxFallbackDecision(this.reason);
  final String reason;
}

/// Resolves App Links / Universal Links / custom-scheme URIs and FCM push
/// payloads into flavor-appropriate named routes (`NAVIGATION_SPECIFICATION.md` §7).
abstract final class DeepLinkRouter {
  static DeepLinkDecision resolveUri(
    Uri uri, {
    required AppFlavor flavor,
  }) {
    final segments = <String>[
      if (uri.scheme != 'http' && uri.scheme != 'https' && uri.host.isNotEmpty)
        uri.host,
      ...uri.pathSegments.where((s) => s.isNotEmpty),
    ];
    final clean = segments.isNotEmpty && segments.first == 'l'
        ? segments.sublist(1)
        : segments;

    if (clean.length < 2) {
      return const OpenInboxFallbackDecision('Unknown link destination.');
    }

    final head = clean[0];
    final id = clean[1];
    final prefix = flavor == AppFlavor.field ? '/field' : '/admin';

    return switch (head) {
      'defects' => OpenRouteDecision('$prefix/defects/$id'),
      'tasks' => flavor == AppFlavor.field
          ? OpenRouteDecision('/field/tasks/$id')
          : OpenRouteDecision('/admin/defects/$id'),
      'inspections' => OpenRouteDecision('$prefix/inspections/$id'),
      'units' => clean.length >= 3 && clean[1] == 'qr'
          ? OpenRouteDecision('/field/qr-scan?token=${Uri.encodeComponent(clean[2])}')
          : OpenRouteDecision('$prefix/units/$id'),
      'invite' => OpenRouteDecision('/accept-invitation?token=$id'),
      'reset-password' => OpenRouteDecision('/reset-password?token=$id'),
      'handover' => OpenRouteDecision('$prefix/handover/$id'),
      'verify' => OpenRouteDecision('/verify/${Uri.encodeComponent(id)}'),
      'documents' => OpenRouteDecision('$prefix/documents/$id'),
      _ => const OpenInboxFallbackDecision(
          'This link cannot be opened on this screen.',
        ),
    };
  }

  static DeepLinkDecision resolveResource({
    required String? resourceType,
    required String? resourceId,
    required String? organizationId,
    required String? activeOrganizationId,
    required AppFlavor flavor,
  }) {
    if (resourceType == null ||
        resourceType.isEmpty ||
        resourceId == null ||
        resourceId.isEmpty) {
      return const OpenInboxFallbackDecision('Notification target unavailable.');
    }

    final prefix = flavor == AppFlavor.field ? '/field' : '/admin';
    final route = switch (resourceType) {
      'defect' => '$prefix/defects/$resourceId',
      'repair_task' || 'task' => flavor == AppFlavor.field
          ? '/field/tasks/$resourceId'
          : '/admin/defects/$resourceId',
      'inspection' => '$prefix/inspections/$resourceId',
      'unit' => '$prefix/units/$resourceId',
      'handover' => '$prefix/handover/$resourceId',
      'document' => '$prefix/documents/$resourceId',
      _ => null,
    };

    if (route == null) {
      return const OpenInboxFallbackDecision('Notification target unavailable.');
    }

    if (organizationId != null &&
        organizationId.isNotEmpty &&
        activeOrganizationId != null &&
        organizationId != activeOrganizationId) {
      return SwitchOrgRequiredDecision(
        organizationId: organizationId,
        targetRoute: route,
      );
    }

    return OpenRouteDecision(route);
  }
}
