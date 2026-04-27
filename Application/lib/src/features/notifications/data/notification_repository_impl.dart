import '../../../core/services/backend_simulator_service.dart';
import '../domain/app_notification.dart';
import '../domain/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl({required BackendSimulatorService backend})
    : _backend = backend;

  final BackendSimulatorService _backend;

  @override
  Future<List<AppNotification>> getNotifications() {
    return _backend.fetchNotifications();
  }

  @override
  Future<void> markRead(String notificationId) {
    return _backend.markNotificationRead(notificationId);
  }
}
