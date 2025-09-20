import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/di.dart';
import '../common/widgets/common_widgets.dart';
import '../common/theme.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  late String studentId;
  bool isLoading = true;

  double overallPercent = 0.0;
  Map<String, double> subjectWisePercent = {};
  Map<String, Map<String, int>> facultyWiseStats = {};
  int absentDays30 = 0;
  int absentDays60 = 0;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    final currentUser = userRepo.getCurrentUser();
    if (currentUser == null) return;

    studentId = currentUser.id;
    _loadData();
  }

  void _loadData() {
    setState(() {
      isLoading = true;
    });

    overallPercent = analyticsService.getStudentOverallPercent(studentId);
    subjectWisePercent = analyticsService.getStudentSubjectWisePercent(
      studentId,
    );
    facultyWiseStats = analyticsService.getStudentFacultyWise(studentId);
    absentDays30 = analyticsService.getStudentAbsentDays(
      studentId,
      daysBack: 30,
    );
    absentDays60 = analyticsService.getStudentAbsentDays(
      studentId,
      daysBack: 60,
    );

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Dashboard')),
      body: isLoading
          ? const LoadingWidget(message: 'Loading your analytics...')
          : RefreshIndicator(
              onRefresh: () async => _loadData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOverallSection(),
                    const SizedBox(height: 24),
                    _buildAbsenceSection(),
                    const SizedBox(height: 24),
                    _buildSubjectWiseSection(),
                    const SizedBox(height: 24),
                    _buildFacultyWiseSection(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildOverallSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overall Attendance',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: Stack(
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 60,
                          sections: [
                            PieChartSectionData(
                              value: overallPercent,
                              color: AppTheme.getPercentageColor(
                                overallPercent,
                              ),
                              title: '',
                              radius: 40,
                            ),
                            PieChartSectionData(
                              value: 100 - overallPercent,
                              color: Colors.grey[300]!,
                              title: '',
                              radius: 40,
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${overallPercent.toStringAsFixed(1)}%',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.getPercentageColor(
                                      overallPercent,
                                    ),
                                  ),
                            ),
                            Text(
                              'Present',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  _getAttendanceMessage(overallPercent),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.getPercentageColor(overallPercent),
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAbsenceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Absence Summary',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: InfoCard(
                title: 'Days Absent\n(Last 30 days)',
                value: absentDays30.toString(),
                icon: Icons.calendar_month,
                color: absentDays30 >= 5 ? Colors.red : Colors.orange,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InfoCard(
                title: 'Days Absent\n(Last 60 days)',
                value: absentDays60.toString(),
                icon: Icons.date_range,
                color: absentDays60 >= 10 ? Colors.red : Colors.orange,
              ),
            ),
          ],
        ),

        if (absentDays30 >= 5) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning, color: Colors.red),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Warning: You have been absent for $absentDays30 days in the last month. This may affect your eligibility.',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSubjectWiseSection() {
    if (subjectWisePercent.isEmpty) {
      return const EmptyState(
        title: 'No Subject Data',
        message: 'No attendance data available for subjects',
        icon: Icons.book,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subject-wise Attendance',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 100,
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '${value.toInt()}%',
                                style: const TextStyle(fontSize: 12),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 60,
                            getTitlesWidget: (value, meta) {
                              final subjects = subjectWisePercent.keys.toList();
                              if (value.toInt() < subjects.length) {
                                final subject = subjects[value.toInt()];
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    subject.split(
                                      ' - ',
                                    )[0], // Show only subject code
                                    style: const TextStyle(fontSize: 10),
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: subjectWisePercent.entries.map((entry) {
                        final index = subjectWisePercent.keys.toList().indexOf(
                          entry.key,
                        );
                        final percentage = entry.value;
                        return BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: percentage,
                              color: AppTheme.getPercentageColor(percentage),
                              width: 20,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                ...subjectWisePercent.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppTheme.getPercentageColor(entry.value),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.key,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          '${entry.value.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.getPercentageColor(entry.value),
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

  Widget _buildFacultyWiseSection() {
    if (facultyWiseStats.isEmpty) {
      return const EmptyState(
        title: 'No Faculty Data',
        message: 'No attendance data available for faculty',
        icon: Icons.person,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Faculty-wise Attendance',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        ...facultyWiseStats.entries.map((entry) {
          final facultyName = entry.key;
          final stats = entry.value;
          final present = stats['present'] ?? 0;
          final absent = stats['absent'] ?? 0;
          final total = present + absent;
          final percentage = total > 0 ? (present / total) * 100 : 0.0;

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
                        child: Text(
                          facultyName,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.getPercentageColor(percentage),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  LinearProgressIndicator(
                    value: percentage / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.getPercentageColor(percentage),
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Text(
                        'Present: $present',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.green[600],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Absent: $absent',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: Colors.red[600]),
                      ),
                      const Spacer(),
                      Text(
                        'Total: $total',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  String _getAttendanceMessage(double percentage) {
    if (percentage >= 85) {
      return 'Excellent attendance! Keep it up!';
    } else if (percentage >= 75) {
      return 'Good attendance. You meet the minimum requirement.';
    } else if (percentage >= 65) {
      return 'Attendance is below recommended level. Try to improve.';
    } else {
      return 'Critical: Your attendance is very low. Immediate attention needed!';
    }
  }
}
