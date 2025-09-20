class User {
  final String id;
  final String name;
  final String role; // student, teacher, admin
  final String? rollNo;
  final String? phone;
  final String? parentPhone;

  const User({
    required this.id,
    required this.name,
    required this.role,
    this.rollNo,
    this.phone,
    this.parentPhone,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'rollNo': rollNo,
    'phone': phone,
    'parentPhone': parentPhone,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'],
    role: json['role'],
    rollNo: json['rollNo'],
    phone: json['phone'],
    parentPhone: json['parentPhone'],
  );

  User copyWith({
    String? id,
    String? name,
    String? role,
    String? rollNo,
    String? phone,
    String? parentPhone,
  }) => User(
    id: id ?? this.id,
    name: name ?? this.name,
    role: role ?? this.role,
    rollNo: rollNo ?? this.rollNo,
    phone: phone ?? this.phone,
    parentPhone: parentPhone ?? this.parentPhone,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
