class Employee {
  final String id;
  final String name;
  final DateTime dateOfJoining;
  final bool isActive;
  final String? role;
  final String? department;

  const Employee({
    required this.id,
    required this.name,
    required this.dateOfJoining,
    required this.isActive,
    this.role,
    this.department,
  });

  bool get isFiveYearsPlusActive {
    if (!isActive) return false;
    final now = DateTime.now();
    final fiveYearsAgo = DateTime(now.year - 5, now.month, now.day);
    return dateOfJoining.isBefore(fiveYearsAgo);
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dateOfJoining': dateOfJoining.toUtc().millisecondsSinceEpoch,
      'isActive': isActive,
      if (role != null) 'role': role,
      if (department != null) 'department': department,
    };
  }

  factory Employee.fromMap(String id, Map<String, dynamic> map) {
    return Employee(
      id: id,
      name: map['name'] as String,
      dateOfJoining: DateTime.fromMillisecondsSinceEpoch(
        (map['dateOfJoining'] as num).toInt(),
        isUtc: true,
      ).toLocal(),
      isActive: map['isActive'] as bool,
      role: map['role'] as String?,
      department: map['department'] as String?,
    );
  }
}


