import '../core/di.dart';
import '../core/constants.dart';
import '../data/models/user.dart';
import '../data/models/attendance.dart';
import '../data/models/session.dart';
import '../data/models/period.dart';

class AnalyticsService {
  // Student Analytics
  double getStudentOverallPercent(String studentId) {
    final attendanceRecords = mockDB.getAttendanceByStudent(studentId);
    if (attendanceRecords.isEmpty) return 0.0;

    final presentCount = attendanceRecords.where((a) => a.isPresent).length;
    return (presentCount / attendanceRecords.length) * 100;
  }

  Map<String, double> getStudentSubjectWisePercent(String studentId) {
    final attendanceRecords = mockDB.getAttendanceByStudent(studentId);
    final sessions = mockDB.getAllSessions();
    final periods = mockDB.getAllPeriods();

    Map<String, List<bool>> subjectAttendance = {};

    for (final attendance in attendanceRecords) {
      final session = sessions
          .where((s) => s.id == attendance.sessionId)
          .firstOrNull;
      if (session == null) continue;

      final period = periods.where((p) => p.id == session.periodId).firstOrNull;
      if (period == null) continue;

      subjectAttendance.putIfAbsent(period.subject, () => []);
      subjectAttendance[period.subject]!.add(attendance.isPresent);
    }

    Map<String, double> result = {};
    for (final entry in subjectAttendance.entries) {
      final presentCount = entry.value.where((present) => present).length;
      result[entry.key] = (presentCount / entry.value.length) * 100;
    }

    return result;
  }

  Map<String, Map<String, int>> getStudentFacultyWise(String studentId) {
    final attendanceRecords = mockDB.getAttendanceByStudent(studentId);
    final sessions = mockDB.getAllSessions();
    final periods = mockDB.getAllPeriods();
    final teachers = mockDB.getUsersByRole(AppConstants.roleTeacher);

    Map<String, Map<String, int>> facultyStats = {};

    for (final attendance in attendanceRecords) {
      final session = sessions
          .where((s) => s.id == attendance.sessionId)
          .firstOrNull;
      if (session == null) continue;

      final period = periods.where((p) => p.id == session.periodId).firstOrNull;
      if (period == null) continue;

      final teacher = teachers
          .where((t) => t.id == period.teacherId)
          .firstOrNull;
      if (teacher == null) continue;

      facultyStats.putIfAbsent(teacher.name, () => {'present': 0, 'absent': 0});
      if (attendance.isPresent) {
        facultyStats[teacher.name]!['present'] =
            facultyStats[teacher.name]!['present']! + 1;
      } else {
        facultyStats[teacher.name]!['absent'] =
            facultyStats[teacher.name]!['absent']! + 1;
      }
    }

    return facultyStats;
  }

  int getStudentAbsentDays(String studentId, {int daysBack = 30}) {
    final cutoffDate = DateTime.now().subtract(Duration(days: daysBack));
    final attendanceRecords = mockDB
        .getAttendanceByStudent(studentId)
        .where((a) => a.markedAt.isAfter(cutoffDate) && a.isAbsent)
        .toList();

    // Count unique days (not individual periods)
    Set<String> absentDates = {};
    for (final attendance in attendanceRecords) {
      final dateStr =
          '${attendance.markedAt.year}-${attendance.markedAt.month}-${attendance.markedAt.day}';
      absentDates.add(dateStr);
    }

    return absentDates.length;
  }

  // Faculty Analytics
  double getFacultyClassAverage(String teacherId) {
    final sessions = mockDB
        .getSessionsByTeacher(teacherId)
        .where((s) => s.isClosed)
        .toList();
    if (sessions.isEmpty) return 0.0;

    double totalPercentage = 0.0;
    int validSessions = 0;

    for (final session in sessions) {
      final attendanceRecords = mockDB.getAttendanceBySession(session.id);
      if (attendanceRecords.isEmpty) continue;

      final presentCount = attendanceRecords.where((a) => a.isPresent).length;
      final percentage = (presentCount / attendanceRecords.length) * 100;

      totalPercentage += percentage;
      validSessions++;
    }

    return validSessions > 0 ? totalPercentage / validSessions : 0.0;
  }

  List<Map<String, dynamic>> getFacultyTrendData(
    String teacherId, {
    int daysBack = 7,
  }) {
    final cutoffDate = DateTime.now().subtract(Duration(days: daysBack));
    final sessions = mockDB
        .getSessionsByTeacher(teacherId)
        .where((s) => s.isClosed && s.startedAt.isAfter(cutoffDate))
        .toList();

    sessions.sort((a, b) => a.startedAt.compareTo(b.startedAt));

    List<Map<String, dynamic>> trendData = [];

    for (final session in sessions) {
      final attendanceRecords = mockDB.getAttendanceBySession(session.id);
      if (attendanceRecords.isEmpty) continue;

      final presentCount = attendanceRecords.where((a) => a.isPresent).length;
      final percentage = (presentCount / attendanceRecords.length) * 100;

      trendData.add({'date': session.startedAt, 'percentage': percentage});
    }

    return trendData;
  }

  // Admin Analytics
  List<User> getStudentsWithAbsentStreak({int days = 5}) {
    final students = mockDB.getUsersByRole(AppConstants.roleStudent);
    List<User> absentStudents = [];

    for (final student in students) {
      final absentDays = getStudentAbsentDays(
        student.id,
        daysBack: days * 2,
      ); // Check wider range
      if (absentDays >= days) {
        absentStudents.add(student);
      }
    }

    return absentStudents;
  }

  Map<String, dynamic> getOverallStats() {
    final students = mockDB.getUsersByRole(AppConstants.roleStudent);
    final teachers = mockDB.getUsersByRole(AppConstants.roleTeacher);
    final sessions = mockDB.getAllSessions();
    final attendanceRecords = mockDB.getAllAttendance();

    final presentCount = attendanceRecords.where((a) => a.isPresent).length;
    final overallAttendancePercent = attendanceRecords.isNotEmpty
        ? (presentCount / attendanceRecords.length) * 100
        : 0.0;

    return {
      'totalStudents': students.length,
      'totalTeachers': teachers.length,
      'totalSessions': sessions.length,
      'activeSessions': sessions.where((s) => s.isOpen).length,
      'overallAttendancePercent': overallAttendancePercent,
      'totalAttendanceRecords': attendanceRecords.length,
    };
  }

  List<Map<String, dynamic>> getStudentWiseStats() {
    final students = mockDB.getUsersByRole(AppConstants.roleStudent);
    List<Map<String, dynamic>> stats = [];

    for (final student in students) {
      final overallPercent = getStudentOverallPercent(student.id);
      final absentDays = getStudentAbsentDays(student.id);
      final attendanceCount = mockDB.getAttendanceByStudent(student.id).length;

      stats.add({
        'student': student,
        'overallPercent': overallPercent,
        'absentDays': absentDays,
        'attendanceCount': attendanceCount,
      });
    }

    return stats;
  }

  List<Map<String, dynamic>> getFacultyWiseStats() {
    final teachers = mockDB.getUsersByRole(AppConstants.roleTeacher);
    List<Map<String, dynamic>> stats = [];

    for (final teacher in teachers) {
      final classAverage = getFacultyClassAverage(teacher.id);
      final sessionCount = mockDB.getSessionsByTeacher(teacher.id).length;
      final activeSessionCount = mockDB
          .getSessionsByTeacher(teacher.id)
          .where((s) => s.isOpen)
          .length;

      stats.add({
        'teacher': teacher,
        'classAverage': classAverage,
        'sessionCount': sessionCount,
        'activeSessionCount': activeSessionCount,
      });
    }

    return stats;
  }
}
