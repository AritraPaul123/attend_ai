import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/di.dart';
import '../../core/constants.dart';
import '../common/widgets/common_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? selectedRole;
  String? selectedUserId;
  bool isLoading = false;

  final Map<String, List<Map<String, String>>> roleUsers = {
    AppConstants.roleTeacher: [
      {'id': 'T1', 'name': 'Dr. Sarah Johnson'},
      {'id': 'T2', 'name': 'Prof. Michael Chen'},
    ],
    AppConstants.roleStudent: [
      {'id': 'S1', 'name': 'Alice Smith (2024001)'},
      {'id': 'S2', 'name': 'Bob Wilson (2024002)'},
      {'id': 'S3', 'name': 'Carol Davis (2024003)'},
      {'id': 'S4', 'name': 'David Brown (2024004)'},
      {'id': 'S5', 'name': 'Emma Johnson (2024005)'},
      {'id': 'S6', 'name': 'Frank Miller (2024006)'},
      {'id': 'S7', 'name': 'Grace Lee (2024007)'},
      {'id': 'S8', 'name': 'Henry Wang (2024008)'},
    ],
    AppConstants.roleAdmin: [
      {'id': 'A1', 'name': 'Admin User'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),

              // App Logo and Title
              Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.school,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'E-ttendance',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Smart Attendance Monitoring System',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),

              const SizedBox(height: 48),

              // Role Selection
              Text(
                'Select Your Role',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              for (final role in [
                AppConstants.roleTeacher,
                AppConstants.roleStudent,
                AppConstants.roleAdmin,
              ])
                _buildRoleCard(role),

              const SizedBox(height: 24),

              // User Selection
              if (selectedRole != null) ...[
                Text(
                  'Select User Account',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),

                Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.3,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: roleUsers[selectedRole]!
                          .map((user) => _buildUserTile(user))
                          .toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],

              // Login Button
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),
              ElevatedButton(
                onPressed: selectedUserId != null && !isLoading
                    ? _handleLogin
                    : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),

              const SizedBox(height: 16),

              // Demo Mode Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Demo Mode',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: mockDB.getBoolSetting(AppConstants.demoModeKey),
                    onChanged: (value) {
                      setState(() {
                        mockDB.saveSetting(AppConstants.demoModeKey, value);
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(String role) {
    final isSelected = selectedRole == role;
    final icon = _getRoleIcon(role);
    final title = _getRoleTitle(role);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isSelected ? 4 : 1,
      child: InkWell(
        onTap: () {
          setState(() {
            selectedRole = role;
            selectedUserId = null; // Reset user selection
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: Theme.of(context).primaryColor, width: 2)
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 32,
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Colors.grey[600],
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Theme.of(context).primaryColor : null,
                ),
              ),
              const Spacer(),
              if (isSelected)
                Icon(Icons.check_circle, color: Theme.of(context).primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserTile(Map<String, String> user) {
    final isSelected = selectedUserId == user['id'];

    return InkWell(
      onTap: () {
        setState(() {
          selectedUserId = user['id'];
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor.withOpacity(0.1)
              : null,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                user['name']![0],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                user['name']!,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: Theme.of(context).primaryColor),
          ],
        ),
      ),
    );
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case AppConstants.roleTeacher:
        return Icons.person;
      case AppConstants.roleStudent:
        return Icons.school;
      case AppConstants.roleAdmin:
        return Icons.admin_panel_settings;
      default:
        return Icons.person;
    }
  }

  String _getRoleTitle(String role) {
    switch (role) {
      case AppConstants.roleTeacher:
        return 'Teacher';
      case AppConstants.roleStudent:
        return 'Student';
      case AppConstants.roleAdmin:
        return 'Admin';
      default:
        return role;
    }
  }

  Future<void> _handleLogin() async {
    if (selectedUserId == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      await userRepo.setCurrentUser(selectedUserId!);

      if (!mounted) return;

      // Navigate to appropriate home screen
      switch (selectedRole) {
        case AppConstants.roleTeacher:
          context.go('/teacher');
          break;
        case AppConstants.roleStudent:
          context.go('/student');
          break;
        case AppConstants.roleAdmin:
          context.go('/admin');
          break;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
