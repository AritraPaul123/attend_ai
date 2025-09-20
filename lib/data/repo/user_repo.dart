import '../models/user.dart';
import '../../core/di.dart';

class UserRepo {
  Future<User?> login(String userId) async {
    return mockDB.getUser(userId);
  }

  Future<void> saveUser(User user) async {
    await mockDB.saveUser(user);
  }

  User? getCurrentUser() {
    final userId = mockDB.getSetting<String>('current_user_id');
    return userId != null ? mockDB.getUser(userId) : null;
  }

  Future<void> setCurrentUser(String userId) async {
    await mockDB.saveSetting('current_user_id', userId);
  }

  Future<void> logout() async {
    await mockDB.saveSetting('current_user_id', null);
  }

  List<User> getAllUsers() {
    return mockDB.getAllUsers();
  }

  List<User> getUsersByRole(String role) {
    return mockDB.getUsersByRole(role);
  }

  User? getUser(String id) {
    return mockDB.getUser(id);
  }
}
