import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/security/session_service.dart';
import '../../../../core/services/deep_link_router.dart';
import '../../../../core/utils/id_gen.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/notification_models.dart';
import '../../domain/repositories/notification_repository.dart';

/// Controller for Inbox (`F/A-NTF-01`, `M2-08`, `FR-NTF-01/02`).
class InboxController extends GetxController {
  InboxController(this._repo, this._session, this._config);

  final NotificationRepository _repo;
  final SessionService _session;
  final AppConfig _config;

  final state = Rx<ViewState<List<NotificationItem>>>(const Loading());
  final pushEnabled = false.obs;
  final unreadCount = 0.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _repo.listNotifications();
    switch (res) {
      case Ok(:final value):
        unreadCount.value = value.where((n) => n.isUnread).length;
        state.value = value.isEmpty ? const Empty() : Success(value);
      case Err(:final failure):
        state.value = Failure(failure);
    }
  }

  Future<void> enablePushNotifications({String? fcmToken}) async {
    final token = fcmToken ?? 'fcm-${IdGen.v7()}';
    final res = await _repo.registerDevice(
      deviceId: 'dev-${_config.flavor.name}',
      clientApp: _config.flavor.wireValue,
      platform: Platform.isIOS ? 'ios' : 'android',
      fcmToken: token,
    );
    switch (res) {
      case Ok():
        pushEnabled.value = true;
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> markAllAsRead() async {
    final res = await _repo.markAllRead();
    if (res case Ok()) {
      await load();
      effects.emit(const ShowMessage(MessageKey.syncCompleted));
    }
  }

  Future<DeepLinkDecision> openNotification(NotificationItem item) async {
    if (item.isUnread) {
      await _repo.markRead(item.id);
      await load();
    }
    return DeepLinkRouter.resolveResource(
      resourceType: item.resourceType,
      resourceId: item.resourceId,
      organizationId: item.organizationId,
      activeOrganizationId: _session.activeOrgId.value,
      flavor: _config.flavor,
    );
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// Shared Inbox view (`F/A-NTF-01`, `M2-08`).
class InboxView extends GetView<InboxController> {
  const InboxView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return KEffectListener(
      bus: controller.effects,
      child: Obx(() {
        return Column(
          children: [
            if (!controller.pushEnabled.value)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KSpacing.s16,
                  KSpacing.s16,
                  KSpacing.s16,
                  0,
                ),
                child: Container(
                  padding: const EdgeInsets.all(KSpacing.s12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: KRadii.mdAll,
                    border: Border.all(color: colors.divider),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.bellRing,
                        size: 20,
                        color: colors.selectedIndicator,
                      ),
                      const SizedBox(width: KSpacing.s12),
                      Expanded(
                        child: Text(
                          'Turn on push alerts for assignments and SLA deadlines.',
                          style: type.body.copyWith(color: colors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: KSpacing.s8),
                      KButton(
                        label: 'Enable',
                        variant: KButtonVariant.secondary,
                        isCompact: true,
                        onPressed: controller.enablePushNotifications,
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: KStateView<List<NotificationItem>>(
                state: controller.state.value,
                onRetry: controller.load,
                messages: const KStateMessages(
                  emptyHeadline: 'No notifications yet',
                  emptyMessage:
                      'Assignments, reminders, and review updates will appear here.',
                ),
                builder: (context, items) {
                  final now = DateTime.now().toUtc();
                  final today = <NotificationItem>[];
                  final earlier = <NotificationItem>[];
                  for (final n in items) {
                    final parsed = DateTime.tryParse(n.createdAt)?.toUtc();
                    final isToday = parsed != null &&
                        parsed.year == now.year &&
                        parsed.month == now.month &&
                        parsed.day == now.day;
                    (isToday ? today : earlier).add(n);
                  }

                  return ListView(
                    padding: const EdgeInsets.all(KSpacing.s16),
                    children: [
                      if (items.any((n) => n.isUnread)) ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: KButton(
                            label: 'Mark all as read',
                            variant: KButtonVariant.tertiary,
                            isCompact: true,
                            onPressed: controller.markAllAsRead,
                          ),
                        ),
                        const SizedBox(height: KSpacing.s8),
                      ],
                      if (today.isNotEmpty) ...[
                        KSection(
                          title: 'Today',
                          children: [
                            for (final item in today)
                              _NotificationRow(
                                item: item,
                                onTap: () => _handleTap(context, item),
                              ),
                          ],
                        ),
                        const SizedBox(height: KSpacing.s16),
                      ],
                      if (earlier.isNotEmpty)
                        KSection(
                          title: 'Earlier',
                          children: [
                            for (final item in earlier)
                              _NotificationRow(
                                item: item,
                                onTap: () => _handleTap(context, item),
                              ),
                          ],
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _handleTap(BuildContext context, NotificationItem item) async {
    final decision = await controller.openNotification(item);
    switch (decision) {
      case OpenRouteDecision(:final route):
        await Get.toNamed<void>(route);
      case SwitchOrgRequiredDecision(:final organizationId, :final targetRoute):
        if (!context.mounted) return;
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Switch organization?'),
            content: const Text(
              'This notification belongs to another organization. Switch now to open it?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Switch organization'),
              ),
            ],
          ),
        );
        if (confirm == true) {
          await Get.find<SessionService>().setActiveOrganization(organizationId);
          await Get.toNamed<void>(targetRoute);
        }
      case OpenInboxFallbackDecision():
        controller.effects.emit(const ShowMessage(MessageKey.actionFailed));
    }
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.item, required this.onTap});

  final NotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    return KListRow(
      title: item.title,
      supporting: item.body,
      leading: Icon(
        item.isUnread ? LucideIcons.dot : LucideIcons.bell,
        color: item.isUnread ? colors.selectedIndicator : colors.textSecondary,
      ),
      trailing: Icon(LucideIcons.chevronRight, color: colors.textSecondary),
      onTap: onTap,
    );
  }
}
