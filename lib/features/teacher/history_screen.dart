import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/di.dart';
import '../../data/models/session.dart';
import '../../data/models/period.dart';
import '../common/widgets/common_widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late String teacherId;
  List<Session> sessions = [];
  DateTime selectedDate = DateTime.now();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    final currentUser = userRepo.getCurrentUser();
    if (currentUser == null) return;

    teacherId = currentUser.id;
    _loadSessions();
  }

  void _loadSessions() {
    setState(() {
      isLoading = true;
    });

    // Get sessions for the past 30 days
    final endDate = DateTime.now().add(const Duration(days: 1));
    final startDate = endDate.subtract(const Duration(days: 30));

    sessions = sessionRepo
        .getSessionsByDateRange(startDate, endDate)
        .where((s) => s.teacherId == teacherId)
        .toList();

    // Sort by date descending
    sessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _showDatePicker,
          ),
        ],
      ),
      body: isLoading
          ? const LoadingWidget(message: 'Loading session history...')
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    if (sessions.isEmpty) {
      return const EmptyState(
        title: 'No Sessions Found',
        message: 'You have not conducted any sessions in the past 30 days',
        icon: Icons.history,
      );
    }

    // Group sessions by date
    final groupedSessions = <String, List<Session>>{};
    for (final session in sessions) {
      final dateKey = DateFormat('yyyy-MM-dd').format(session.startedAt);
      groupedSessions.putIfAbsent(dateKey, () => []).add(session);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groupedSessions.length,
      itemBuilder: (context, index) {
        final dateKey = groupedSessions.keys.elementAt(index);
        final daySessions = groupedSessions[dateKey]!;
        final date = DateTime.parse(dateKey);

        return _buildDateSection(date, daySessions);
      },
    );
  }

  Widget _buildDateSection(DateTime date, List<Session> daySessions) {
    final isToday =
        DateFormat('yyyy-MM-dd').format(date) ==
        DateFormat('yyyy-MM-dd').format(DateTime.now());
    final isYesterday =
        DateFormat('yyyy-MM-dd').format(date) ==
        DateFormat(
          'yyyy-MM-dd',
        ).format(DateTime.now().subtract(const Duration(days: 1)));

    String dateTitle;
    if (isToday) {
      dateTitle = 'Today';
    } else if (isYesterday) {
      dateTitle = 'Yesterday';
    } else {
      dateTitle = DateFormat('EEEE, MMM d').format(date);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Text(
                dateTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '${daySessions.length} session${daySessions.length != 1 ? 's' : ''}',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        ...daySessions.map((session) => _buildSessionCard(session)),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildSessionCard(Session session) {
    final period = timetableRepo.getPeriod(session.periodId);
    if (period == null) return const SizedBox.shrink();

    final stats = attendanceRepo.getSessionStats(session.id);
    final duration = session.duration;
    final attendancePercentage = stats['total']! > 0
        ? (stats['present']! / stats['total']!) * 100
        : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showSessionDetails(session, period, stats),
        borderRadius: BorderRadius.circular(12),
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
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(status: session.isOpen ? 'Active' : 'Completed'),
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
                          'Attendance: ${stats['present']}/${stats['total']} (${attendancePercentage.toStringAsFixed(1)}%)',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: attendancePercentage / 100,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            attendancePercentage >= 75
                                ? Colors.green
                                : attendancePercentage >= 50
                                ? Colors.orange
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Duration',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '${duration.inHours}h ${duration.inMinutes % 60}m',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Started: ${DateFormat('h:mm a').format(session.startedAt)}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                  if (session.endedAt != null) ...[
                    const SizedBox(width: 16),
                    Icon(Icons.stop, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Ended: ${DateFormat('h:mm a').format(session.endedAt!)}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSessionDetails(
    Session session,
    Period period,
    Map<String, int> stats,
  ) {
    final roster = attendanceRepo.getSessionRoster(session.id);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    period.subject,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('EEEE, MMM d, yyyy').format(session.startedAt),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailStat(
                          'Present',
                          stats['present']!.toString(),
                          Colors.green,
                        ),
                      ),
                      Expanded(
                        child: _buildDetailStat(
                          'Absent',
                          stats['absent']!.toString(),
                          Colors.red,
                        ),
                      ),
                      Expanded(
                        child: _buildDetailStat(
                          'Total',
                          stats['total']!.toString(),
                          Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: roster.length,
                itemBuilder: (context, index) {
                  final entry = roster[index];
                  final student = entry['student'];
                  final attendance = entry['attendance'];
                  final status = entry['status'];
                  final markedAt = entry['markedAt'] as DateTime?;

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: status == 'present'
                          ? Colors.green
                          : Colors.red,
                      child: Text(
                        student.name[0],
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(student.name),
                    subtitle: Text('Roll No: ${student.rollNo ?? 'N/A'}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StatusChip(status: status),
                        if (markedAt != null)
                          Text(
                            DateFormat('h:mm a').format(markedAt),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailStat(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDatePicker() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
      // Filter sessions by selected date if needed
      _loadSessions();
    }
  }
}
