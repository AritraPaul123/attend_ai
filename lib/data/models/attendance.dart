class Attendance {
  final String id;
  final String sessionId;
  final String studentId;
  final DateTime markedAt;
  final String status; // \"present\" or \"absent\"
  final double? proximityMeters;
  final bool biometricVerified;
  final String? method; // \"gps\", \"qr\", \"manual\"

  const Attendance({
    required this.id,
    required this.sessionId,
    required this.studentId,
    required this.markedAt,
    required this.status,
    this.proximityMeters,
    required this.biometricVerified,
    this.method,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'sessionId': sessionId,
    'studentId': studentId,
    'markedAt': markedAt.toIso8601String(),
    'status': status,
    'proximityMeters': proximityMeters,
    'biometricVerified': biometricVerified,
    'method': method,
  };

  factory Attendance.fromJson(Map<String, dynamic> json) => Attendance(
    id: json['id'],
    sessionId: json['sessionId'],
    studentId: json['studentId'],
    markedAt: DateTime.parse(json['markedAt']),
    status: json['status'],
    proximityMeters: json['proximityMeters']?.toDouble(),
    biometricVerified: json['biometricVerified'],
    method: json['method'],
  );

  Attendance copyWith({
    String? id,
    String? sessionId,
    String? studentId,
    DateTime? markedAt,
    String? status,
    double? proximityMeters,
    bool? biometricVerified,
    String? method,
  }) => Attendance(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    studentId: studentId ?? this.studentId,
    markedAt: markedAt ?? this.markedAt,
    status: status ?? this.status,
    proximityMeters: proximityMeters ?? this.proximityMeters,
    biometricVerified: biometricVerified ?? this.biometricVerified,
    method: method ?? this.method,
  );

  bool get isPresent => status == 'present';
  bool get isAbsent => status == 'absent';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Attendance && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
