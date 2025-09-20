import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/di.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/models/session.dart';
import '../../data/models/period.dart';
import '../common/widgets/common_widgets.dart';

class MarkAttendanceSheet extends StatefulWidget {
  final Session session;
  final String studentId;
  final VoidCallback onSuccess;

  const MarkAttendanceSheet({
    super.key,
    required this.session,
    required this.studentId,
    required this.onSuccess,
  });

  @override
  State<MarkAttendanceSheet> createState() => _MarkAttendanceSheetState();
}

class _MarkAttendanceSheetState extends State<MarkAttendanceSheet> {
  bool isLoading = false;
  String? errorMessage;
  Position? currentPosition;
  double? distanceFromSession;
  bool locationChecked = false;
  bool biometricChecked = false;
  Period? period;

  @override
  void initState() {
    super.initState();
    period = timetableRepo.getPeriod(widget.session.periodId);
    _checkLocation();
  }

  Future<void> _checkLocation() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      currentPosition = await locationService.getCurrentPosition();

      if (currentPosition != null) {
        distanceFromSession = Utils.haversineDistance(
          currentPosition!.latitude,
          currentPosition!.longitude,
          widget.session.gpsLatitude,
          widget.session.gpsLongitude,
        );

        setState(() {
          locationChecked = true;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage =
              'Unable to get your location. Please enable location services.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error getting location: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _authenticateAndMark() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Biometric authentication
      final biometricResult = await biometricService.authenticate(
        reason: 'Authenticate to mark your attendance',
      );

      if (!biometricResult) {
        setState(() {
          errorMessage = 'Biometric authentication failed';
          isLoading = false;
        });
        return;
      }

      setState(() {
        biometricChecked = true;
      });

      // Mark attendance
      await attendanceRepo.markAttendance(
        sessionId: widget.session.id,
        studentId: widget.studentId,
        studentLatitude: currentPosition!.latitude,
        studentLongitude: currentPosition!.longitude,
        biometricVerified: biometricResult,
      );

      widget.onSuccess();
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to mark attendance: $e';
        isLoading = false;
        biometricChecked = false;
      });
    }
  }

  Future<void> _markByQR() async {
    final qrCode = await _showQRInputDialog();
    if (qrCode == null) return;

    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Biometric authentication
      final biometricResult = await biometricService.authenticate(
        reason: 'Authenticate to mark your attendance via QR',
      );

      if (!biometricResult) {
        setState(() {
          errorMessage = 'Biometric authentication failed';
          isLoading = false;
        });
        return;
      }

      // Mark attendance by QR
      await attendanceRepo.markAttendanceByQR(
        sessionId: widget.session.id,
        studentId: widget.studentId,
        qrCode: qrCode,
        biometricVerified: biometricResult,
      );

      widget.onSuccess();
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to mark attendance: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            'Mark Attendance',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (period != null)
            Text(
              period!.subject,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).primaryColor,
              ),
            ),

          const SizedBox(height: 32),

          if (isLoading)
            const LoadingWidget(message: 'Processing...')
          else if (errorMessage != null)
            _buildErrorSection()
          else if (!locationChecked)
            _buildLocationCheckSection()
          else
            _buildAttendanceSection(),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildErrorSection() {
    return Column(
      children: [
        Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
        const SizedBox(height: 16),
        Text(
          'Error',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.red[600],
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          errorMessage!,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _checkLocation,
                child: const Text('Retry'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationCheckSection() {
    return Column(
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(
          'Checking your location...',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Please make sure location services are enabled',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAttendanceSection() {
    final isDemoMode = mockDB.getBoolSetting(AppConstants.demoModeKey);
    final isQRMode = mockDB.getBoolSetting(AppConstants.qrModeKey);
    final isWithinRadius = distanceFromSession! <= widget.session.radiusMeters;

    return Column(
      children: [
        // Location Status
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: (isWithinRadius || isDemoMode)
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: (isWithinRadius || isDemoMode) ? Colors.green : Colors.red,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    (isWithinRadius || isDemoMode)
                        ? Icons.location_on
                        : Icons.location_off,
                    color: (isWithinRadius || isDemoMode)
                        ? Colors.green
                        : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      (isWithinRadius || isDemoMode)
                          ? 'You are within the class area'
                          : 'You are outside the class area',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: (isWithinRadius || isDemoMode)
                            ? Colors.green[700]
                            : Colors.red[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Distance: ${Utils.formatDistance(distanceFromSession!)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Spacer(),
                  Text(
                    'Required: ${Utils.formatDistance(widget.session.radiusMeters)}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
              if (isDemoMode) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Demo Mode Active',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Authentication Steps
        if (biometricChecked)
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
                  'Biometric authentication successful',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue),
            ),
            child: Row(
              children: [
                const Icon(Icons.fingerprint, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Biometric authentication required',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 32),

        // Action Buttons
        Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (isWithinRadius || isDemoMode) && !biometricChecked
                    ? _authenticateAndMark
                    : null,
                icon: const Icon(Icons.fingerprint),
                label: const Text('Mark Present'),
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

            if (isQRMode) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _markByQR,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Mark via QR Code'),
                ),
              ),
            ],

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<String?> _showQRInputDialog() async {
    final controller = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter QR Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the QR code shown by your teacher:'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'QR Code',
                hintText: 'e.g., ABC12345',
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final code = controller.text.trim();
              if (code.isNotEmpty) {
                Navigator.of(context).pop(code);
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}
