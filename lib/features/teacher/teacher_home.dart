import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/di.dart';
import '../../core/constants.dart';
import '../../data/models/period.dart';
import '../../data/models/session.dart';
import '../common/widgets/common_widgets.dart';

class TeacherHome extends StatefulWidget {
  const TeacherHome({super.key});

  @override
  State<TeacherHome> createState() => _TeacherHomeState();
}

class _TeacherHomeState extends State<TeacherHome> {
  late String teacherId;
  List<Period> todaysPeriods = [];
  List<Session> activeSessions = [];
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

    teacherId = currentUser.id;
    _loadData();
  }

  void _loadData() {
    setState(() {
      todaysPeriods = timetableRepo.getTodaysPeriods(
        teacherId,
        AppConstants.roleTeacher,
      );
      activeSessions = sessionRepo
          .getSessionsByTeacher(teacherId)
          .where((s) => s.isOpen)
          .toList();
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
        title: const Text('Teacher Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/teacher/history'),
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'demo_mode',
                child: Text('Toggle Demo Mode'),
              ),
              const PopupMenuItem(
                value: 'qr_mode',
                child: Text('Toggle QR Mode'),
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
              _buildActiveSessionsSection(),
              const SizedBox(height: 24),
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
              currentUser?.name ?? 'Teacher',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).primaryColor,
              ),
            ),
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
    final todaysSessions = sessionRepo
        .getTodaysSessions()
        .where((s) => s.teacherId == teacherId)
        .toList();

    final completedSessions = todaysSessions.where((s) => s.isClosed).length;
    final avgAttendance = analyticsService.getFacultyClassAverage(teacherId);

    return Row(
      children: [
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
            title: 'Active Sessions',
            value: activeSessions.length.toString(),
            icon: Icons.live_tv,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: InfoCard(
            title: 'Avg Attendance',
            value: '${avgAttendance.toStringAsFixed(1)}%',
            icon: Icons.trending_up,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveSessionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Active Sessions',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (activeSessions.isNotEmpty)
              TextButton(
                onPressed: () {
                  // Show all active sessions
                },
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (activeSessions.isEmpty)
          const EmptyState(
            title: 'No Active Sessions',
            message: 'Start attendance for one of your classes below',
            icon: Icons.schedule,
          )
        else
          ...activeSessions.map((session) => _buildActiveSessionCard(session)),
      ],
    );
  }

  Widget _buildActiveSessionCard(Session session) {
    final period = timetableRepo.getPeriod(session.periodId);
    if (period == null) return const SizedBox.shrink();

    final stats = attendanceRepo.getSessionStats(session.id);
    final duration = DateTime.now().difference(session.startedAt);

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
                      Text(
                        '${period.startTime} - ${period.endTime}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.live_tv, size: 14, color: Colors.green),
                      const SizedBox(width: 4),
                      Text(
                        'LIVE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Present: ${stats['present']} / ${stats['total']}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: stats['total']! > 0
                            ? stats['present']! / stats['total']!
                            : 0,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Running ${duration.inMinutes}m',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        context.push('/teacher/roster/${session.id}'),
                    icon: const Icon(Icons.people),
                    label: const Text('View Roster'),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _endSession(session.id),
                  icon: const Icon(Icons.stop),
                  label: const Text('End Session'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
    final existingSession = sessionRepo
        .getAllSessions()
        .where(
          (s) =>
              s.periodId == period.id && s.startedAt.day == DateTime.now().day,
        )
        .firstOrNull;

    final canStart = existingSession == null;
    final isActive = existingSession?.isOpen ?? false;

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
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${period.startTime} - ${period.endTime}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                          const SizedBox(width: 16),
                          Icon(Icons.people, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            '${period.studentIds.length} students',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (isActive)
                  const StatusChip(status: 'Active')
                else if (existingSession?.isClosed ?? false)
                  const StatusChip(status: 'Completed')
                else
                  ElevatedButton.icon(
                    onPressed: canStart ? () => _startSession(period) : null,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),

            if (existingSession != null) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Session ${existingSession.isOpen ? "started" : "ended"} at ${DateFormat('h:mm a').format(existingSession.startedAt)}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    ),
                  ),
                  if (existingSession.isOpen)
                    TextButton(
                      onPressed: () =>
                          context.push('/teacher/roster/${existingSession.id}'),
                      child: const Text('View Live'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _startSession(Period period) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Starting attendance session...'),
            ],
          ),
        ),
      );

      // Get current location
      final position = await locationService.getCurrentPosition();
      if (position == null) {
        throw Exception(
          'Unable to get current location. Please enable location services.',
        );
      }

      // Generate QR code if QR mode is enabled
      String? qrCode;
      if (mockDB.getBoolSetting(AppConstants.qrModeKey)) {
        qrCode = const Uuid().v4().substring(0, 8).toUpperCase();
      }

      final session = await sessionRepo.startSession(
        periodId: period.id,
        teacherId: teacherId,
        gpsLatitude: position.latitude,
        gpsLongitude: position.longitude,
        qrCode: qrCode,
      );

      if (!mounted) return;
      Navigator.of(context).pop();

      _loadData();

      // Navigate to live roster
      context.push('/teacher/roster/${session.id}');
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to start session: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _endSession(String sessionId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Session'),
        content: const Text(
          'Are you sure you want to end this attendance session?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('End Session'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await sessionRepo.endSession(sessionId);
      _loadData();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session ended successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to end session: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
      case 'qr_mode':
        final currentValue = mockDB.getBoolSetting(AppConstants.qrModeKey);
        mockDB.saveSetting(AppConstants.qrModeKey, !currentValue);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('QR mode ${!currentValue ? "enabled" : "disabled"}'),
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
