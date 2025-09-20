import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../../core/di.dart';
import '../../data/models/session.dart';
import '../../data/models/period.dart';
import '../common/widgets/common_widgets.dart';

class LiveRosterScreen extends StatefulWidget {
  final String sessionId;

  const LiveRosterScreen({super.key, required this.sessionId});

  @override
  State<LiveRosterScreen> createState() => _LiveRosterScreenState();
}

class _LiveRosterScreenState extends State<LiveRosterScreen> {
  Session? session;
  Period? period;
  List<Map<String, dynamic>> roster = [];
  StreamSubscription? _rosterSubscription;
  Timer? _refreshTimer;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _setupRealTimeUpdates();
  }

  @override
  void dispose() {
    _rosterSubscription?.cancel();
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _initializeData() {
    session = sessionRepo.getSession(widget.sessionId);
    if (session != null) {
      period = timetableRepo.getPeriod(session!.periodId);
    }
    _loadRoster();
  }

  void _setupRealTimeUpdates() {
    // Listen to roster changes
    _rosterSubscription = attendanceRepo.rosterStream.listen((rosterData) {
      if (rosterData.containsKey(widget.sessionId)) {
        _loadRoster();
      }
    });

    // Refresh every 30 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        _loadRoster();
      }
    });
  }

  void _loadRoster() {
    setState(() {
      roster = attendanceRepo.getSessionRoster(widget.sessionId);
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (session == null || period == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Session Not Found')),
        body: const Center(
          child: Text('Session not found or has been deleted.'),
        ),
      );
    }

    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Live Roster')),
        body: const LoadingWidget(message: 'Loading roster...'),
      );
    }

    final stats = attendanceRepo.getSessionStats(widget.sessionId);
    final duration = DateTime.now().difference(session!.startedAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Roster'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadRoster),
          if (session!.isOpen)
            IconButton(
              icon: const Icon(Icons.stop),
              onPressed: _showEndSessionDialog,
            ),
        ],
      ),
      body: Column(
        children: [
          _buildSessionHeader(stats, duration),
          Expanded(child: _buildRosterList()),
        ],
      ),
      floatingActionButton: session!.isOpen
          ? FloatingActionButton.extended(
              onPressed: _showQRCode,
              icon: const Icon(Icons.qr_code),
              label: const Text('Show QR'),
            )
          : null,
    );
  }

  Widget _buildSessionHeader(Map<String, int> stats, Duration duration) {
    return Container(
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      period!.subject,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${period!.startTime} - ${period!.endTime}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Started: ${DateFormat('h:mm a').format(session!.startedAt)}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: session!.isOpen ? Colors.green : Colors.grey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      session!.isOpen ? 'LIVE' : 'ENDED',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${duration.inHours}h ${duration.inMinutes % 60}m',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Present',
                  stats['present']!,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Absent', stats['absent']!, Colors.red),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Total', stats['total']!, Colors.blue),
              ),
            ],
          ),

          const SizedBox(height: 12),

          LinearProgressIndicator(
            value: stats['total']! > 0
                ? stats['present']! / stats['total']!
                : 0,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            minHeight: 8,
          ),

          const SizedBox(height: 8),

          Text(
            '${stats['total']! > 0 ? ((stats['present']! / stats['total']!) * 100).toStringAsFixed(1) : 0}% Attendance',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, int value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 24,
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

  Widget _buildRosterList() {
    if (roster.isEmpty) {
      return const EmptyState(
        title: 'No Students Enrolled',
        message: 'No students are enrolled in this class',
        icon: Icons.people_outline,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: roster.length,
      itemBuilder: (context, index) {
        final entry = roster[index];
        final student = entry['student'];
        final attendance = entry['attendance'];
        final status = entry['status'];
        final markedAt = entry['markedAt'] as DateTime?;
        final proximityMeters = entry['proximityMeters'] as double?;
        final biometricVerified = entry['biometricVerified'] as bool;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: status == 'present' ? Colors.green : Colors.red,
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
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Roll No: ${student.rollNo ?? 'N/A'}'),
                if (markedAt != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('h:mm a').format(markedAt),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      if (proximityMeters != null) ...[
                        const SizedBox(width: 12),
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${proximityMeters.toStringAsFixed(0)}m',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                StatusChip(
                  status: status,
                  time: markedAt != null
                      ? DateFormat('h:mm').format(markedAt)
                      : null,
                ),
                if (attendance != null && biometricVerified)
                  const Icon(Icons.fingerprint, size: 16, color: Colors.green),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showQRCode() {
    if (session?.qrCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('QR code not available for this session')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Attendance QR Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  // QR Code would go here - using text for demo
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.qr_code,
                          size: 100,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'QR Code',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Code: ${session!.qrCode}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Students can scan this QR code to mark attendance',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEndSessionDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Session'),
        content: const Text(
          'Are you sure you want to end this attendance session? '
          'Students will no longer be able to mark attendance.',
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

    if (confirm == true) {
      try {
        await sessionRepo.endSession(widget.sessionId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Session ended successfully'),
              backgroundColor: Colors.green,
            ),
          );

          // Refresh the session data
          _initializeData();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to end session: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
