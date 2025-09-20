import 'package:hive/hive.dart';
import '../data/models/user.dart';
import '../data/models/period.dart';
import '../data/models/session.dart';
import '../data/models/attendance.dart';

class MockDB {
  late Box<dynamic> _usersBox;
  late Box<dynamic> _periodsBox;
  late Box<dynamic> _sessionsBox;
  late Box<dynamic> _attendanceBox;
  late Box<dynamic> _settingsBox;

  MockDB() {
    _usersBox = Hive.box('users');
    _periodsBox = Hive.box('periods');
    _sessionsBox = Hive.box('sessions');
    _attendanceBox = Hive.box('attendance');
    _settingsBox = Hive.box('settings');
  }

  // Users
  Future<void> saveUser(User user) async {
    await _usersBox.put(user.id, user.toJson());
  }

  User? getUser(String id) {
    final data = _usersBox.get(id);
    return data != null ? User.fromJson(Map<String, dynamic>.from(data)) : null;
  }

  List<User> getAllUsers() {
    return _usersBox.values
        .map((data) => User.fromJson(Map<String, dynamic>.from(data)))
        .toList();
  }

  List<User> getUsersByRole(String role) {
    return getAllUsers().where((user) => user.role == role).toList();
  }

  // Periods
  Future<void> savePeriod(Period period) async {
    await _periodsBox.put(period.id, period.toJson());
  }

  Period? getPeriod(String id) {
    final data = _periodsBox.get(id);
    return data != null
        ? Period.fromJson(Map<String, dynamic>.from(data))
        : null;
  }

  List<Period> getAllPeriods() {
    return _periodsBox.values
        .map((data) => Period.fromJson(Map<String, dynamic>.from(data)))
        .toList();
  }

  List<Period> getPeriodsByTeacher(String teacherId) {
    return getAllPeriods()
        .where((period) => period.teacherId == teacherId)
        .toList();
  }

  List<Period> getPeriodsByStudent(String studentId) {
    return getAllPeriods()
        .where((period) => period.studentIds.contains(studentId))
        .toList();
  }

  List<Period> getPeriodsByWeekday(String weekday) {
    return getAllPeriods()
        .where((period) => period.weekday == weekday)
        .toList();
  }

  // Sessions
  Future<void> saveSession(Session session) async {
    await _sessionsBox.put(session.id, session.toJson());
  }

  Session? getSession(String id) {
    final data = _sessionsBox.get(id);
    return data != null
        ? Session.fromJson(Map<String, dynamic>.from(data))
        : null;
  }

  List<Session> getAllSessions() {
    return _sessionsBox.values
        .map((data) => Session.fromJson(Map<String, dynamic>.from(data)))
        .toList();
  }

  List<Session> getSessionsByTeacher(String teacherId) {
    return getAllSessions()
        .where((session) => session.teacherId == teacherId)
        .toList();
  }

  List<Session> getOpenSessions() {
    return getAllSessions().where((session) => session.isOpen).toList();
  }

  // Attendance
  Future<void> saveAttendance(Attendance attendance) async {
    await _attendanceBox.put(attendance.id, attendance.toJson());
  }

  Attendance? getAttendance(String id) {
    final data = _attendanceBox.get(id);
    return data != null
        ? Attendance.fromJson(Map<String, dynamic>.from(data))
        : null;
  }

  List<Attendance> getAllAttendance() {
    return _attendanceBox.values
        .map((data) => Attendance.fromJson(Map<String, dynamic>.from(data)))
        .toList();
  }

  List<Attendance> getAttendanceBySession(String sessionId) {
    return getAllAttendance()
        .where((attendance) => attendance.sessionId == sessionId)
        .toList();
  }

  List<Attendance> getAttendanceByStudent(String studentId) {
    return getAllAttendance()
        .where((attendance) => attendance.studentId == studentId)
        .toList();
  }

  Attendance? getAttendanceBySessionAndStudent(
    String sessionId,
    String studentId,
  ) {
    return getAllAttendance()
        .where(
          (attendance) =>
              attendance.sessionId == sessionId &&
              attendance.studentId == studentId,
        )
        .firstOrNull;
  }

  // Settings
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  T? getSetting<T>(String key) {
    return _settingsBox.get(key);
  }

  bool getBoolSetting(String key, {bool defaultValue = false}) {
    return _settingsBox.get(key, defaultValue: defaultValue);
  }

  // Clear all data (for testing)
  Future<void> clearAll() async {
    await _usersBox.clear();
    await _periodsBox.clear();
    await _sessionsBox.clear();
    await _attendanceBox.clear();
    await _settingsBox.clear();
  }
}
