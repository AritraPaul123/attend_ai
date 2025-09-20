import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/attendance.dart';
import '../../core/di.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';

class AttendanceRepo {
  final StreamController<Map<String, List<Attendance>>> _rosterController =
      StreamController<Map<String, List<Attendance>>>.broadcast();

  Stream<Map<String, List<Attendance>>> get rosterStream =>
      _rosterController.stream;

  Future<Attendance?> markAttendance({
    required String sessionId,
    required String studentId,
    required double studentLatitude,
    required double studentLongitude,
    required bool biometricVerified,
    String method = 'gps',
  }) async {
    // Check if session is valid
    if (!sessionRepo.canMarkAttendance(sessionId)) {
      throw Exception('Session is not available for attendance marking');
    }

    // Check if already marked
    final existingAttendance = mockDB.getAttendanceBySessionAndStudent(
      sessionId,
      studentId,
    );
    if (existingAttendance != null) {
      throw Exception('Attendance already marked for this session');
    }

    final session = sessionRepo.getSession(sessionId);
    if (session == null) {
      throw Exception('Session not found');
    }

    // Calculate proximity
    final distance = Utils.haversineDistance(
      studentLatitude,
      studentLongitude,
      session.gpsLatitude,
      session.gpsLongitude,
    );

    // Check if within radius (unless demo mode or QR method)
    final isDemoMode = mockDB.getBoolSetting(AppConstants.demoModeKey);
    if (!isDemoMode && method == 'gps' && distance > session.radiusMeters) {
      throw Exception(
        'You are ${Utils.formatDistance(distance)} away from the class. '
        'Please move closer (within ${Utils.formatDistance(session.radiusMeters)})',
      );
    }

    final attendance = Attendance(
      id: const Uuid().v4(),
      sessionId: sessionId,
      studentId: studentId,
      markedAt: DateTime.now(),
      status: AppConstants.attendanceStatusPresent,
      proximityMeters: distance,
      biometricVerified: biometricVerified,
      method: method,
    );

    await mockDB.saveAttendance(attendance);
    _notifyRosterChanged(sessionId);

    // Notify teacher about attendance
    final student = userRepo.getUser(studentId);
    final period = timetableRepo.getPeriod(session.periodId);
    if (student != null && period != null) {
      notificationService.showAttendanceMarked(student.name, period.subject);
    }

    return attendance;
  }

  Future<Attendance?> markAttendanceByQR({
    required String sessionId,
    required String studentId,
    required String qrCode,
    required bool biometricVerified,
  }) async {
    final session = sessionRepo.getSession(sessionId);
    if (session == null || session.qrCode != qrCode) {
      throw Exception('Invalid QR code');
    }

    // Use session center as student location for QR method
    return await markAttendance(
      sessionId: sessionId,
      studentId: studentId,
      studentLatitude: session.gpsLatitude,
      studentLongitude: session.gpsLongitude,
      biometricVerified: biometricVerified,
      method: 'qr',
    );
  }

  Attendance? getAttendance(String id) {
    return mockDB.getAttendance(id);
  }

  List<Attendance> getAllAttendance() {
    return mockDB.getAllAttendance();
  }

  List<Attendance> getAttendanceBySession(String sessionId) {
    return mockDB.getAttendanceBySession(sessionId);
  }

  List<Attendance> getAttendanceByStudent(String studentId) {
    return mockDB.getAttendanceByStudent(studentId);
  }

  Attendance? getAttendanceBySessionAndStudent(
    String sessionId,
    String studentId,
  ) {
    return mockDB.getAttendanceBySessionAndStudent(sessionId, studentId);
  }

  /// Get roster data for a session (all students with their attendance status)
  List<Map<String, dynamic>> getSessionRoster(String sessionId) {
    final session = sessionRepo.getSession(sessionId);
    if (session == null) return [];

    final period = timetableRepo.getPeriod(session.periodId);
    if (period == null) return [];

    final attendanceRecords = getAttendanceBySession(sessionId);
    List<Map<String, dynamic>> roster = [];

    for (final studentId in period.studentIds) {
      final student = userRepo.getUser(studentId);
      if (student == null) continue;

      final attendance = attendanceRecords
          .where((a) => a.studentId == studentId)
          .firstOrNull;

      roster.add({
        'student': student,
        'attendance': attendance,
        'status': attendance?.status ?? 'absent',
        'markedAt': attendance?.markedAt,
        'proximityMeters': attendance?.proximityMeters,
        'biometricVerified': attendance?.biometricVerified ?? false,
      });
    }

    // Sort by roll number or name
    roster.sort((a, b) {
      final rollA = a['student'].rollNo ?? a['student'].name;
      final rollB = b['student'].rollNo ?? b['student'].name;
      return rollA.compareTo(rollB);
    });

    return roster;
  }

  /// Get attendance statistics for a session
  Map<String, int> getSessionStats(String sessionId) {
    final roster = getSessionRoster(sessionId);

    int presentCount = 0;
    int absentCount = 0;

    for (final entry in roster) {
      if (entry['status'] == 'present') {
        presentCount++;
      } else {
        absentCount++;
      }
    }

    return {
      'present': presentCount,
      'absent': absentCount,
      'total': roster.length,
    };
  }

  void _notifyRosterChanged(String sessionId) {
    final rosterData = {sessionId: getAttendanceBySession(sessionId)};
    _rosterController.add(rosterData);
  }

  void dispose() {
    _rosterController.close();
  }
}
