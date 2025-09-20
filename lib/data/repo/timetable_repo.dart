import '../models/period.dart';
import '../../core/di.dart';
import '../../core/constants.dart';

class TimetableRepo {
  Future<void> savePeriod(Period period) async {
    await mockDB.savePeriod(period);
  }

  Period? getPeriod(String id) {
    return mockDB.getPeriod(id);
  }

  List<Period> getAllPeriods() {
    return mockDB.getAllPeriods();
  }

  List<Period> getPeriodsByTeacher(String teacherId) {
    return mockDB.getPeriodsByTeacher(teacherId);
  }

  List<Period> getPeriodsByStudent(String studentId) {
    return mockDB.getPeriodsByStudent(studentId);
  }

  List<Period> getTodaysPeriods(String? userId, String? role) {
    if (userId == null || role == null) return [];

    final today = AppConstants.weekdays[DateTime.now().weekday - 1];
    final todaysPeriods = mockDB.getPeriodsByWeekday(today);

    if (role == AppConstants.roleTeacher) {
      return todaysPeriods.where((p) => p.teacherId == userId).toList();
    } else if (role == AppConstants.roleStudent) {
      return todaysPeriods.where((p) => p.studentIds.contains(userId)).toList();
    }

    return todaysPeriods;
  }

  List<Period> getPeriodsByWeekday(String weekday) {
    return mockDB.getPeriodsByWeekday(weekday);
  }

  /// Get current period based on time
  Period? getCurrentPeriod(String? userId, String? role) {
    final todaysPeriods = getTodaysPeriods(userId, role);
    final now = DateTime.now();
    final currentTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    for (final period in todaysPeriods) {
      if (_isTimeInRange(currentTime, period.startTime, period.endTime)) {
        return period;
      }
    }

    return null;
  }

  /// Get next period based on time
  Period? getNextPeriod(String? userId, String? role) {
    final todaysPeriods = getTodaysPeriods(userId, role);
    final now = DateTime.now();
    final currentTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    for (final period in todaysPeriods) {
      if (_isTimeBefore(currentTime, period.startTime)) {
        return period;
      }
    }

    return null;
  }

  bool _isTimeInRange(String currentTime, String startTime, String endTime) {
    final current = _timeToMinutes(currentTime);
    final start = _timeToMinutes(startTime);
    final end = _timeToMinutes(endTime);

    return current >= start && current <= end;
  }

  bool _isTimeBefore(String currentTime, String targetTime) {
    final current = _timeToMinutes(currentTime);
    final target = _timeToMinutes(targetTime);

    return current < target;
  }

  int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  String formatTimeRange(String startTime, String endTime) {
    return '$startTime - $endTime';
  }
}
