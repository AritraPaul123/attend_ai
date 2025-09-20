import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/di.dart';
import '../../core/constants.dart';
import '../../data/models/period.dart';
import '../../data/models/session.dart';
import '../common/widgets/common_widgets.dart';
import 'mark_attendance_sheet.dart';

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  late String studentId;
  List<Period> todaysPeriods = [];
  Session? activeSession;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    final currentUser = userRepo.getCurrentUser();
    if (currentUser == null) {
      context.go('/login');
      return;
    }

    studentId = currentUser.id;
    _loadData();
  }

  void _loadData() {
    setState(() {
      todaysPeriods = timetableRepo.getTodaysPeriods(
        studentId,
        AppConstants.roleStudent,
      );
      activeSession = sessionRepo.getActiveSessionForStudent(studentId);
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: LoadingWidget(message: 'Loading your schedule...'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () => context.push('/student/dashboard'),
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'demo_mode',
                child: Text('Toggle Demo Mode'),
              ),
              const PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 16),
              _buildQuickStats(),
              const SizedBox(height: 24),
              if (activeSession != null) ...[
                _buildActiveSessionSection(),
                const SizedBox(height: 24),
              ],
              _buildTodaysScheduleSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    final currentUser = userRepo.getCurrentUser();
    final now = DateTime.now();
    final timeOfDay = now.hour < 12
        ? 'Morning'
        : (now.hour < 17 ? 'Afternoon' : 'Evening');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good $timeOfDay!',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              currentUser?.name ?? 'Student',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).primaryColor,
              ),
            ),
            if (currentUser?.rollNo != null) ...[
              const SizedBox(height: 4),
              Text(
                'Roll No: ${currentUser!.rollNo}',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              DateFormat('EEEE, MMMM d, yyyy').format(now),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final overallPercent = analyticsService.getStudentOverallPercent(studentId);
    final absentDays = analyticsService.getStudentAbsentDays(studentId);
    final attendanceCount = attendanceRepo
        .getAttendanceByStudent(studentId)
        .length;

    return Row(
      children: [
        Expanded(
          child: InfoCard(
            title: 'Overall Attendance',
            value: '${overallPercent.toStringAsFixed(1)}%',
            icon: Icons.trending_up,
            color: overallPercent >= 75
                ? Colors.green
                : overallPercent >= 50
                ? Colors.orange
                : Colors.red,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: InfoCard(
            title: "Today's Classes",
            value: todaysPeriods.length.toString(),
            icon: Icons.class_,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: InfoCard(
            title: 'Days Absent',
            value: absentDays.toString(),
            icon: Icons.warning,
            color: absentDays >= 5 ? Colors.red : Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveSessionSection() {
    final period = timetableRepo.getPeriod(activeSession!.periodId);
    if (period == null) return const SizedBox.shrink();

    final alreadyMarked =
        attendanceRepo.getAttendanceBySessionAndStudent(
          activeSession!.id,
          studentId,
        ) !=
        null;

    final duration = DateTime.now().difference(activeSession!.startedAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active Session',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        Card(
          elevation: 4,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor.withOpacity(0.1),
                  Theme.of(context).primaryColor.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            period.subject,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${period.startTime} - ${period.endTime}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.live_tv,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'LIVE',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Started ${duration.inMinutes} minutes ago',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                if (alreadyMarked)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          'Attendance already marked!',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showMarkAttendanceSheet(),
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Mark Attendance'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTodaysScheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's Schedule",
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        if (todaysPeriods.isEmpty)
          const EmptyState(
            title: 'No Classes Today',
            message: 'You have no scheduled classes for today',
            icon: Icons.event_available,
          )
        else
          ...todaysPeriods.map((period) => _buildPeriodCard(period)),
      ],
    );
  }

  Widget _buildPeriodCard(Period period) {
    final teacher = userRepo.getUser(period.teacherId);
    final session = sessionRepo
        .getAllSessions()
        .where(
          (s) =>
              s.periodId == period.id && s.startedAt.day == DateTime.now().day,
        )
        .firstOrNull;

    final attendance = session != null
        ? attendanceRepo.getAttendanceBySessionAndStudent(session.id, studentId)
        : null;

    String statusText = 'Scheduled';
    Color statusColor = Colors.grey;

    if (session != null) {
      if (session.isOpen) {
        statusText = 'Active';
        statusColor = Colors.green;
      } else if (attendance != null) {
        statusText = attendance.isPresent ? 'Present' : 'Absent';
        statusColor = attendance.isPresent ? Colors.green : Colors.red;
      } else {
        statusText = 'Absent';
        statusColor = Colors.red;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        period.subject,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      if (teacher != null)
                        Text(
                          teacher.name,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                    ],
                  ),
                ),
                StatusChip(status: statusText),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '${period.startTime} - ${period.endTime}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                ),
                const Spacer(),
                if (attendance != null && attendance.markedAt != null)
                  Text(
                    'Marked at ${DateFormat('h:mm a').format(attendance.markedAt!)}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showMarkAttendanceSheet() {
    if (activeSession == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => MarkAttendanceSheet(
        session: activeSession!,
        studentId: studentId,
        onSuccess: () {
          _loadData();
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Attendance marked successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'demo_mode':
        final currentValue = mockDB.getBoolSetting(AppConstants.demoModeKey);
        mockDB.saveSetting(AppConstants.demoModeKey, !currentValue);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Demo mode ${!currentValue ? "enabled" : "disabled"}',
            ),
          ),
        );
        break;
      case 'logout':
        userRepo.logout();
        context.go('/login');
        break;
    }
  }
}
