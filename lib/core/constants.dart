class AppConstants {
  // Session settings
  static const double defaultRadiusMeters = 30.0;
  static const int sessionTimeoutMinutes = 120; // 2 hours

  // Analytics thresholds
  static const int absentDaysThreshold = 5;

  // Demo mode settings
  static const String demoModeKey = 'demo_mode';
  static const String qrModeKey = 'qr_mode';

  // User roles
  static const String roleStudent = 'student';
  static const String roleTeacher = 'teacher';
  static const String roleAdmin = 'admin';

  // Session status
  static const String sessionStatusOpen = 'open';
  static const String sessionStatusClosed = 'closed';

  // Attendance status
  static const String attendanceStatusPresent = 'present';
  static const String attendanceStatusAbsent = 'absent';

  // Weekdays
  static const List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  // Sample subjects
  static const List<String> subjects = [
    'CS101 - Computer Programming',
    'MA102 - Advanced Mathematics',
    'EC103 - Electronics Circuits',
    'PH104 - Applied Physics',
    'EN105 - Technical English',
  ];
}
