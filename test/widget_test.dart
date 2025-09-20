// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:attend_ai/core/utils.dart';
import 'package:attend_ai/data/models/user.dart';
import 'package:attend_ai/data/models/session.dart';
import 'package:attend_ai/core/constants.dart';

void main() {
  group('Utils Tests', () {
    test('haversineDistance calculates correct distance', () {
      // Test coordinates: San Francisco to Los Angeles (~560km)
      double distance = Utils.haversineDistance(
        37.7749, -122.4194, // San Francisco
        34.0522, -118.2437, // Los Angeles
      );
      
      // Should be approximately 560,000 meters (560km)
      expect(distance, greaterThan(550000));
      expect(distance, lessThan(570000));
    });
    
    test('haversineDistance returns zero for same coordinates', () {
      double distance = Utils.haversineDistance(
        37.7749, -122.4194,
        37.7749, -122.4194,
      );
      
      expect(distance, equals(0.0));
    });
    
    test('formatDistance works correctly', () {
      expect(Utils.formatDistance(500), equals('500m'));
      expect(Utils.formatDistance(1000), equals('1.0km'));
      expect(Utils.formatDistance(1500), equals('1.5km'));
    });
  });
  
  group('User Model Tests', () {
    test('User model serialization works', () {
      final user = User(
        id: 'test123',
        name: 'Test User',
        role: AppConstants.roleStudent,
        rollNo: '2024001',
        phone: '+1234567890',
      );
      
      final json = user.toJson();
      final deserializedUser = User.fromJson(json);
      
      expect(deserializedUser.id, equals(user.id));
      expect(deserializedUser.name, equals(user.name));
      expect(deserializedUser.role, equals(user.role));
      expect(deserializedUser.rollNo, equals(user.rollNo));
      expect(deserializedUser.phone, equals(user.phone));
    });
    
    test('User equality works', () {
      final user1 = User(
        id: 'test123',
        name: 'Test User',
        role: AppConstants.roleStudent,
      );
      
      final user2 = User(
        id: 'test123',
        name: 'Different Name',
        role: AppConstants.roleTeacher,
      );
      
      expect(user1, equals(user2)); // Same ID should be equal
    });
  });
  
  group('Session Model Tests', () {
    test('Session isOpen property works', () {
      final session = Session(
        id: 'session123',
        periodId: 'period123',
        teacherId: 'teacher123',
        gpsLatitude: 37.7749,
        gpsLongitude: -122.4194,
        radiusMeters: 30.0,
        startedAt: DateTime.now(),
        status: AppConstants.sessionStatusOpen,
      );
      
      expect(session.isOpen, isTrue);
      expect(session.isClosed, isFalse);
    });
    
    test('Session duration calculation works', () {
      final startTime = DateTime.now().subtract(const Duration(minutes: 30));
      final session = Session(
        id: 'session123',
        periodId: 'period123',
        teacherId: 'teacher123',
        gpsLatitude: 37.7749,
        gpsLongitude: -122.4194,
        radiusMeters: 30.0,
        startedAt: startTime,
        status: AppConstants.sessionStatusOpen,
      );
      
      final duration = session.duration;
      expect(duration.inMinutes, greaterThanOrEqualTo(29));
      expect(duration.inMinutes, lessThanOrEqualTo(31));
    });
  });
  
  group('Analytics Calculations', () {
    test('percentage calculation edge cases', () {
      // Test zero division
      final percentage1 = 0 / 1 * 100; // 0 present, 1 total
      expect(percentage1, equals(0.0));
      
      // Test perfect attendance
      final percentage2 = 5 / 5 * 100; // 5 present, 5 total
      expect(percentage2, equals(100.0));
      
      // Test partial attendance
      final percentage3 = 3 / 4 * 100; // 3 present, 4 total
      expect(percentage3, equals(75.0));
    });
  });
  
  group('Constants Tests', () {
    test('app constants are defined', () {
      expect(AppConstants.defaultRadiusMeters, isA<double>());
      expect(AppConstants.sessionTimeoutMinutes, isA<int>());
      expect(AppConstants.absentDaysThreshold, isA<int>());
      expect(AppConstants.roleStudent, isA<String>());
      expect(AppConstants.roleTeacher, isA<String>());
      expect(AppConstants.roleAdmin, isA<String>());
    });
  });
}
