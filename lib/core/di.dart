import 'package:hive_flutter/hive_flutter.dart';
import '../services/mock_db.dart';
import '../services/location_service.dart';
import '../services/biometric_service.dart';
import '../services/notification_service.dart';
import '../services/analytics_service.dart';
import '../data/repo/user_repo.dart';
import '../data/repo/timetable_repo.dart';
import '../data/repo/session_repo.dart';
import '../data/repo/attendance_repo.dart';

late MockDB mockDB;
late LocationService locationService;
late BiometricService biometricService;
late NotificationService notificationService;
late AnalyticsService analyticsService;
late UserRepo userRepo;
late TimetableRepo timetableRepo;
late SessionRepo sessionRepo;
late AttendanceRepo attendanceRepo;

Future<void> setupDI() async {
  // Initialize Hive boxes
  await Hive.openBox('users');
  await Hive.openBox('periods');
  await Hive.openBox('sessions');
  await Hive.openBox('attendance');
  await Hive.openBox('settings');

  // Initialize services
  mockDB = MockDB();
  locationService = LocationService();
  biometricService = BiometricService();
  notificationService = NotificationService();
  analyticsService = AnalyticsService();

  // Initialize repositories
  userRepo = UserRepo();
  timetableRepo = TimetableRepo();
  sessionRepo = SessionRepo();
  attendanceRepo = AttendanceRepo();
}
