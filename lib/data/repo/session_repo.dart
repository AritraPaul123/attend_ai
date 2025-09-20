import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/session.dart';
import '../../core/di.dart';
import '../../core/constants.dart';

class SessionRepo {
  final StreamController<List<Session>> _activeSessionsController =
      StreamController<List<Session>>.broadcast();

  Stream<List<Session>> get activeSessionsStream =>
      _activeSessionsController.stream;

  Future<Session> startSession({
    required String periodId,
    required String teacherId,
    required double gpsLatitude,
    required double gpsLongitude,
    double radiusMeters = AppConstants.defaultRadiusMeters,
    String? qrCode,
  }) async {
    final session = Session(
      id: const Uuid().v4(),
      periodId: periodId,
      teacherId: teacherId,
      gpsLatitude: gpsLatitude,
      gpsLongitude: gpsLongitude,
      radiusMeters: radiusMeters,
      startedAt: DateTime.now(),
      status: AppConstants.sessionStatusOpen,
      qrCode: qrCode,
    );

    await mockDB.saveSession(session);
    _notifyActiveSessionsChanged();

    // Notify via notification service
    final period = timetableRepo.getPeriod(periodId);
    if (period != null) {
      notificationService.showSessionStarted(
        period.subject,
        timetableRepo.formatTimeRange(period.startTime, period.endTime),
      );
    }

    return session;
  }

  Future<Session?> endSession(String sessionId) async {
    final session = mockDB.getSession(sessionId);
    if (session == null || !session.isOpen) return null;

    final updatedSession = session.copyWith(
      endedAt: DateTime.now(),
      status: AppConstants.sessionStatusClosed,
    );

    await mockDB.saveSession(updatedSession);
    _notifyActiveSessionsChanged();

    // Notify via notification service
    final period = timetableRepo.getPeriod(session.periodId);
    if (period != null) {
      notificationService.showSessionEnded(
        period.subject,
        timetableRepo.formatTimeRange(period.startTime, period.endTime),
      );
    }

    return updatedSession;
  }

  Session? getSession(String id) {
    return mockDB.getSession(id);
  }

  List<Session> getAllSessions() {
    return mockDB.getAllSessions();
  }

  List<Session> getSessionsByTeacher(String teacherId) {
    return mockDB.getSessionsByTeacher(teacherId);
  }

  List<Session> getOpenSessions() {
    return mockDB.getOpenSessions();
  }

  /// Get active session for a specific student based on their enrolled periods
  Session? getActiveSessionForStudent(String studentId) {
    final studentPeriods = timetableRepo.getPeriodsByStudent(studentId);
    final openSessions = getOpenSessions();

    for (final session in openSessions) {
      final period = studentPeriods
          .where((p) => p.id == session.periodId)
          .firstOrNull;
      if (period != null) {
        return session;
      }
    }

    return null;
  }

  /// Check if session is valid for attendance marking
  bool canMarkAttendance(String sessionId) {
    final session = getSession(sessionId);
    if (session == null || !session.isOpen) return false;

    // Check if session hasn't timed out
    final now = DateTime.now();
    final sessionDuration = now.difference(session.startedAt).inMinutes;

    return sessionDuration <= AppConstants.sessionTimeoutMinutes;
  }

  /// Get sessions for a specific date range
  List<Session> getSessionsByDateRange(DateTime startDate, DateTime endDate) {
    return getAllSessions()
        .where(
          (s) =>
              s.startedAt.isAfter(startDate) && s.startedAt.isBefore(endDate),
        )
        .toList();
  }

  /// Get sessions for today
  List<Session> getTodaysSessions() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return getSessionsByDateRange(startOfDay, endOfDay);
  }

  void _notifyActiveSessionsChanged() {
    _activeSessionsController.add(getOpenSessions());
  }

  void dispose() {
    _activeSessionsController.close();
  }
}
