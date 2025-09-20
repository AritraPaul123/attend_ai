import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/di.dart';
import '../../core/constants.dart';
import '../../data/models/user.dart';
import '../common/widgets/common_widgets.dart';
import '../common/theme.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool isLoading = true;

  Map<String, dynamic> overallStats = {};
  List<Map<String, dynamic>> studentStats = [];
  List<Map<String, dynamic>> facultyStats = [];
  List<User> absentStudents = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadData() {
    setState(() {
      isLoading = true;
    });

    overallStats = analyticsService.getOverallStats();
    studentStats = analyticsService.getStudentWiseStats();
    facultyStats = analyticsService.getFacultyWiseStats();
    absentStudents = analyticsService.getStudentsWithAbsentStreak();

    studentStats.sort(
      (a, b) => a['overallPercent'].compareTo(b['overallPercent']),
    );
    facultyStats.sort((a, b) => b['classAverage'].compareTo(a['classAverage']));

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export_csv',
                child: Text('Export CSV'),
              ),
              const PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.dashboard)),
            Tab(text: 'Students', icon: Icon(Icons.school)),
            Tab(text: 'Faculty', icon: Icon(Icons.person)),
          ],
        ),
      ),
      body: isLoading
          ? const LoadingWidget(message: 'Loading dashboard data...')
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildStudentsTab(),
                _buildFacultyTab(),
              ],
            ),
    );
  }

  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOverallStatsSection(),
            const SizedBox(height: 24),
            _buildAlertsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'System Overview',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            InfoCard(
              title: 'Total Students',
              value: overallStats['totalStudents'].toString(),
              icon: Icons.school,
              color: Colors.blue,
            ),
            InfoCard(
              title: 'Total Faculty',
              value: overallStats['totalTeachers'].toString(),
              icon: Icons.person,
              color: Colors.green,
            ),
            InfoCard(
              title: 'Active Sessions',
              value: overallStats['activeSessions'].toString(),
              icon: Icons.live_tv,
              color: Colors.orange,
            ),
            InfoCard(
              title: 'Overall Attendance',
              value:
                  '${overallStats['overallAttendancePercent'].toStringAsFixed(1)}%',
              icon: Icons.trending_up,
              color: AppTheme.getPercentageColor(
                overallStats['overallAttendancePercent'],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAlertsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Alerts & Notifications',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        if (absentStudents.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No students with excessive absences',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(
                        'Students with ${AppConstants.absentDaysThreshold}+ Days Absent',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.red[700],
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  ...absentStudents
                      .take(5)
                      .map(
                        (student) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.red,
                                child: Text(
                                  student.name[0],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    if (student.rollNo != null)
                                      Text(
                                        'Roll: ${student.rollNo}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: Colors.grey[600]),
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                '${analyticsService.getStudentAbsentDays(student.id)} days',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Colors.red[600],
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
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

  Widget _buildStudentsTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${studentStats.length} Students',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: studentStats.length,
            itemBuilder: (context, index) {
              final stat = studentStats[index];
              final student = stat['student'] as User;
              final percentage = stat['overallPercent'] as double;
              final absentDays = stat['absentDays'] as int;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.getPercentageColor(percentage),
                    child: Text(
                      student.name[0],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    student.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Roll: ${student.rollNo ?? 'N/A'} • Absent: $absentDays days',
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.getPercentageColor(percentage),
                        ),
                      ),
                      if (absentDays >= 5)
                        const Icon(Icons.warning, color: Colors.red, size: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFacultyTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          child: Text(
            '${facultyStats.length} Faculty Members',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: facultyStats.length,
            itemBuilder: (context, index) {
              final stat = facultyStats[index];
              final teacher = stat['teacher'] as User;
              final classAverage = stat['classAverage'] as double;
              final sessionCount = stat['sessionCount'] as int;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.getPercentageColor(classAverage),
                    child: Text(
                      teacher.name[0],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    teacher.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('Sessions: $sessionCount'),
                  trailing: Text(
                    '${classAverage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.getPercentageColor(classAverage),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'export_csv':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('CSV export completed (demo)'),
            backgroundColor: Colors.green,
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
