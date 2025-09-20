import 'package:uuid/uuid.dart';
import '../core/di.dart';
import '../core/constants.dart';
import '../data/models/user.dart';
import '../data/models/period.dart';
import '../data/models/session.dart';
import '../data/models/attendance.dart';

class SeedData {
  static const String _seededKey = 'seeded';

  static Future<void> initialize() async {
    final isSeeded = mockDB.getBoolSetting(_seededKey);
    if (isSeeded) return;

    await _seedUsers();
    await _seedPeriods();
    await _seedSampleData();

    await mockDB.saveSetting(_seededKey, true);
    print('✅ Seed data initialized successfully');
  }

  static Future<void> _seedUsers() async {
    // Teachers
    final teachers = [
      User(
        id: 'T1',
        name: 'Dr. Sarah Johnson',
        role: AppConstants.roleTeacher,
        phone: '+1234567890',
      ),
      User(
        id: 'T2',
        name: 'Prof. Michael Chen',
        role: AppConstants.roleTeacher,
        phone: '+1234567891',
      ),
    ];

    // Students
    final students = [
      User(
        id: 'S1',
        name: 'Alice Smith',
        role: AppConstants.roleStudent,
        rollNo: '2024001',
        phone: '+1234567801',
        parentPhone: '+1234567851',
      ),
      User(
        id: 'S2',
        name: 'Bob Wilson',
        role: AppConstants.roleStudent,
        rollNo: '2024002',
        phone: '+1234567802',
        parentPhone: '+1234567852',
      ),
      User(
        id: 'S3',
        name: 'Carol Davis',
        role: AppConstants.roleStudent,
        rollNo: '2024003',
        phone: '+1234567803',
        parentPhone: '+1234567853',
      ),
      User(
        id: 'S4',
        name: 'David Brown',
        role: AppConstants.roleStudent,
        rollNo: '2024004',
        phone: '+1234567804',
        parentPhone: '+1234567854',
      ),
      User(
        id: 'S5',
        name: 'Emma Johnson',
        role: AppConstants.roleStudent,
        rollNo: '2024005',
        phone: '+1234567805',
        parentPhone: '+1234567855',
      ),
      User(
        id: 'S6',
        name: 'Frank Miller',
        role: AppConstants.roleStudent,
        rollNo: '2024006',
        phone: '+1234567806',
        parentPhone: '+1234567856',
      ),
      User(
        id: 'S7',
        name: 'Grace Lee',
        role: AppConstants.roleStudent,
        rollNo: '2024007',
        phone: '+1234567807',
        parentPhone: '+1234567857',
      ),
      User(
        id: 'S8',
        name: 'Henry Wang',
        role: AppConstants.roleStudent,
        rollNo: '2024008',
        phone: '+1234567808',
        parentPhone: '+1234567858',
      ),
    ];

    // Admin
    final admin = User(
      id: 'A1',
      name: 'Admin User',
      role: AppConstants.roleAdmin,
      phone: '+1234567899',
    );

    // Save all users
    for (final teacher in teachers) {
      await mockDB.saveUser(teacher);
    }
    for (final student in students) {
      await mockDB.saveUser(student);
    }
    await mockDB.saveUser(admin);
  }

  static Future<void> _seedPeriods() async {
    final studentIds = ['S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7', 'S8'];

    final periods = [
      // Monday
      Period(
        id: const Uuid().v4(),
        weekday: 'Monday',
        periodNo: 1,
        startTime: '09:00',
        endTime: '10:00',
        subject: 'CS101 - Computer Programming',
        teacherId: 'T1',
        studentIds: studentIds,
      ),
      Period(
        id: const Uuid().v4(),
        weekday: 'Monday',
        periodNo: 2,
        startTime: '10:00',
        endTime: '11:00',
        subject: 'MA102 - Advanced Mathematics',
        teacherId: 'T2',
        studentIds: studentIds,
      ),
      Period(
        id: const Uuid().v4(),
        weekday: 'Monday',
        periodNo: 3,
        startTime: '11:30',
        endTime: '12:30',
        subject: 'EC103 - Electronics Circuits',
        teacherId: 'T1',
        studentIds: studentIds,
      ),

      // Tuesday
      Period(
        id: const Uuid().v4(),
        weekday: 'Tuesday',
        periodNo: 1,
        startTime: '09:00',
        endTime: '10:00',
        subject: 'PH104 - Applied Physics',
        teacherId: 'T2',
        studentIds: studentIds,
      ),
      Period(
        id: const Uuid().v4(),
        weekday: 'Tuesday',
        periodNo: 2,
        startTime: '10:00',
        endTime: '11:00',
        subject: 'CS101 - Computer Programming',
        teacherId: 'T1',
        studentIds: studentIds,
      ),
      Period(
        id: const Uuid().v4(),
        weekday: 'Tuesday',
        periodNo: 3,
        startTime: '11:30',
        endTime: '12:30',
        subject: 'EN105 - Technical English',
        teacherId: 'T2',
        studentIds: studentIds,
      ),

      // Wednesday
      Period(
        id: const Uuid().v4(),
        weekday: 'Wednesday',
        periodNo: 1,
        startTime: '09:00',
        endTime: '10:00',
        subject: 'MA102 - Advanced Mathematics',
        teacherId: 'T2',
        studentIds: studentIds,
      ),
      Period(
        id: const Uuid().v4(),
        weekday: 'Wednesday',
        periodNo: 2,
        startTime: '10:00',
        endTime: '11:00',
        subject: 'EC103 - Electronics Circuits',
        teacherId: 'T1',
        studentIds: studentIds,
      ),
      Period(
        id: const Uuid().v4(),
        weekday: 'Wednesday',
        periodNo: 3,
        startTime: '11:30',
        endTime: '12:30',
        subject: 'PH104 - Applied Physics',
        teacherId: 'T2',
        studentIds: studentIds,
      ),

      // Thursday
      Period(
        id: const Uuid().v4(),
        weekday: 'Thursday',
        periodNo: 1,
        startTime: '09:00',
        endTime: '10:00',
        subject: 'CS101 - Computer Programming',
        teacherId: 'T1',
        studentIds: studentIds,
      ),
      Period(
        id: const Uuid().v4(),
        weekday: 'Thursday',
        periodNo: 2,
        startTime: '10:00',
        endTime: '11:00',
        subject: 'EN105 - Technical English',
        teacherId: 'T2',
        studentIds: studentIds,
      ),

      // Friday
      Period(
        id: const Uuid().v4(),
        weekday: 'Friday',
        periodNo: 1,
        startTime: '09:00',
        endTime: '10:00',
        subject: 'MA102 - Advanced Mathematics',
        teacherId: 'T2',
        studentIds: studentIds,
      ),
      Period(
        id: const Uuid().v4(),
        weekday: 'Friday',
        periodNo: 2,
        startTime: '10:00',
        endTime: '11:00',
        subject: 'EC103 - Electronics Circuits',
        teacherId: 'T1',
        studentIds: studentIds,
      ),
    ];

    for (final period in periods) {
      await mockDB.savePeriod(period);
    }
  }

  static Future<void> _seedSampleData() async {
    // Create some historical sessions and attendance for demo purposes
    final periods = mockDB.getAllPeriods();
    final now = DateTime.now();

    // Create sessions for the past 5 days
    for (int dayOffset = 5; dayOffset >= 1; dayOffset--) {
      final sessionDate = now.subtract(Duration(days: dayOffset));
      final dateKey = AppConstants.weekdays[sessionDate.weekday - 1];
      final dayPeriods = periods.where((p) => p.weekday == dateKey).toList();

      for (final period in dayPeriods) {
        final session = Session(
          id: const Uuid().v4(),
          periodId: period.id,
          teacherId: period.teacherId,
          gpsLatitude: 37.7749, // Sample coordinates (San Francisco)
          gpsLongitude: -122.4194,
          radiusMeters: 30.0,
          startedAt: DateTime(
            sessionDate.year,
            sessionDate.month,
            sessionDate.day,
            int.parse(period.startTime.split(':')[0]),
            int.parse(period.startTime.split(':')[1]),
          ),
          endedAt: DateTime(
            sessionDate.year,
            sessionDate.month,
            sessionDate.day,
            int.parse(period.endTime.split(':')[0]),
            int.parse(period.endTime.split(':')[1]),
          ),
          status: AppConstants.sessionStatusClosed,
        );

        await mockDB.saveSession(session);

        // Create attendance records for this session
        await _createSampleAttendance(session, period.studentIds, dayOffset);
      }
    }
  }

  static Future<void> _createSampleAttendance(
    Session session,
    List<String> studentIds,
    int dayOffset,
  ) async {
    // Simulate realistic attendance patterns
    for (int i = 0; i < studentIds.length; i++) {
      final studentId = studentIds[i];

      // Create some patterns:
      // - Students S7 and S8 have poor attendance (for absent streak demo)
      // - Other students have mostly good attendance with some random absences
      bool isPresent = true;

      if (studentId == 'S7' || studentId == 'S8') {
        // Poor attendance students - 30% chance of being present
        isPresent = (i + dayOffset) % 10 < 3;
      } else {
        // Good students - 85% chance of being present
        isPresent = (i + dayOffset) % 10 < 8;
      }

      if (isPresent) {
        final attendance = Attendance(
          id: const Uuid().v4(),
          sessionId: session.id,
          studentId: studentId,
          markedAt: session.startedAt.add(
            Duration(minutes: i * 2),
          ), // Stagger arrivals
          status: AppConstants.attendanceStatusPresent,
          proximityMeters: 5.0 + (i * 3.0), // Vary distances
          biometricVerified: true,
          method: 'gps',
        );

        await mockDB.saveAttendance(attendance);
      }
    }
  }

  /// Reset all data and reseed (for testing)
  static Future<void> resetAndReseed() async {
    await mockDB.clearAll();
    await mockDB.saveSetting(_seededKey, false);
    await initialize();
  }
}
