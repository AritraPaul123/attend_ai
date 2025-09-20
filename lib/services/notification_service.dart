import 'dart:async';

class NotificationService {
  final StreamController<AppNotification> _notificationController =
      StreamController<AppNotification>.broadcast();

  Stream<AppNotification> get notificationStream =>
      _notificationController.stream;

  void showNotification({
    required String title,
    required String message,
    NotificationType type = NotificationType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final notification = AppNotification(
      title: title,
      message: message,
      type: type,
      timestamp: DateTime.now(),
    );

    _notificationController.add(notification);

    // Also log to console for demo purposes
    print('🔔 NOTIFICATION: $title - $message');
  }

  void showSessionStarted(String subject, String periodTime) {
    showNotification(
      title: 'Session Started',
      message: 'Attendance session for $subject ($periodTime) has begun',
      type: NotificationType.success,
    );
  }

  void showSessionEnded(String subject, String periodTime) {
    showNotification(
      title: 'Session Ended',
      message: 'Attendance session for $subject ($periodTime) has ended',
      type: NotificationType.info,
    );
  }

  void showAttendanceMarked(String studentName, String subject) {
    showNotification(
      title: 'Attendance Marked',
      message: '$studentName marked present for $subject',
      type: NotificationType.success,
    );
  }

  void showAbsenceAlert(List<String> studentNames) {
    if (studentNames.isEmpty) return;

    showNotification(
      title: 'Absence Alert',
      message: '${studentNames.length} student(s) absent for >5 days',
      type: NotificationType.warning,
      duration: const Duration(seconds: 5),
    );
  }

  void showError(String message) {
    showNotification(
      title: 'Error',
      message: message,
      type: NotificationType.error,
      duration: const Duration(seconds: 4),
    );
  }

  void dispose() {
    _notificationController.close();
  }
}

class AppNotification {
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;

  const AppNotification({
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
  });
}

enum NotificationType { info, success, warning, error }
