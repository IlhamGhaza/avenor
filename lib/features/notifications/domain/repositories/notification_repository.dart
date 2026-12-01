import '../../../../core/domain/result.dart';
import '../entities/notification_models.dart';

abstract interface class NotificationRepository {
  Future<Result<List<NotificationItem>>> listNotifications({
    bool unreadOnly = false,
  });

  Future<Result<void>> markRead(String notificationId);

  Future<Result<void>> markAllRead();

  Future<Result<void>> registerDevice({
    required String deviceId,
    required String clientApp,
    required String platform,
    required String fcmToken,
  });

  Future<Result<void>> unregisterDevice({
    required String deviceId,
    required String clientApp,
  });
}
