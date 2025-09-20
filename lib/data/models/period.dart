class Period {
  final String id;
  final String weekday; // Monday, Tuesday, etc.
  final int periodNo; // 1, 2, 3, etc.
  final String startTime; // \"09:00\"
  final String endTime; // \"10:00\"
  final String subject;
  final String teacherId;
  final List<String> studentIds;

  const Period({
    required this.id,
    required this.weekday,
    required this.periodNo,
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.teacherId,
    required this.studentIds,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'weekday': weekday,
    'periodNo': periodNo,
    'startTime': startTime,
    'endTime': endTime,
    'subject': subject,
    'teacherId': teacherId,
    'studentIds': studentIds,
  };

  factory Period.fromJson(Map<String, dynamic> json) => Period(
    id: json['id'],
    weekday: json['weekday'],
    periodNo: json['periodNo'],
    startTime: json['startTime'],
    endTime: json['endTime'],
    subject: json['subject'],
    teacherId: json['teacherId'],
    studentIds: List<String>.from(json['studentIds']),
  );

  Period copyWith({
    String? id,
    String? weekday,
    int? periodNo,
    String? startTime,
    String? endTime,
    String? subject,
    String? teacherId,
    List<String>? studentIds,
  }) => Period(
    id: id ?? this.id,
    weekday: weekday ?? this.weekday,
    periodNo: periodNo ?? this.periodNo,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    subject: subject ?? this.subject,
    teacherId: teacherId ?? this.teacherId,
    studentIds: studentIds ?? this.studentIds,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Period && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
