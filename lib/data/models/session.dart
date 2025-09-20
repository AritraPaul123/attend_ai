class Session {
  final String id;
  final String periodId;
  final String teacherId;
  final double gpsLatitude;
  final double gpsLongitude;
  final double radiusMeters;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String status; // \"open\" or \"closed\"
  final String? qrCode; // Optional QR code for fallback

  const Session({
    required this.id,
    required this.periodId,
    required this.teacherId,
    required this.gpsLatitude,
    required this.gpsLongitude,
    required this.radiusMeters,
    required this.startedAt,
    this.endedAt,
    required this.status,
    this.qrCode,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'periodId': periodId,
    'teacherId': teacherId,
    'gpsLatitude': gpsLatitude,
    'gpsLongitude': gpsLongitude,
    'radiusMeters': radiusMeters,
    'startedAt': startedAt.toIso8601String(),
    'endedAt': endedAt?.toIso8601String(),
    'status': status,
    'qrCode': qrCode,
  };

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    id: json['id'],
    periodId: json['periodId'],
    teacherId: json['teacherId'],
    gpsLatitude: json['gpsLatitude'],
    gpsLongitude: json['gpsLongitude'],
    radiusMeters: json['radiusMeters'],
    startedAt: DateTime.parse(json['startedAt']),
    endedAt: json['endedAt'] != null ? DateTime.parse(json['endedAt']) : null,
    status: json['status'],
    qrCode: json['qrCode'],
  );

  Session copyWith({
    String? id,
    String? periodId,
    String? teacherId,
    double? gpsLatitude,
    double? gpsLongitude,
    double? radiusMeters,
    DateTime? startedAt,
    DateTime? endedAt,
    String? status,
    String? qrCode,
  }) => Session(
    id: id ?? this.id,
    periodId: periodId ?? this.periodId,
    teacherId: teacherId ?? this.teacherId,
    gpsLatitude: gpsLatitude ?? this.gpsLatitude,
    gpsLongitude: gpsLongitude ?? this.gpsLongitude,
    radiusMeters: radiusMeters ?? this.radiusMeters,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    status: status ?? this.status,
    qrCode: qrCode ?? this.qrCode,
  );

  bool get isOpen => status == 'open';
  bool get isClosed => status == 'closed';
  Duration get duration {
    final end = endedAt ?? DateTime.now();
    return end.difference(startedAt);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Session && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
