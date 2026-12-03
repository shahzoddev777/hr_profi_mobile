import 'user_role.dart';

class UserProfile {
  final int id;
  final String fullName;
  final UserRole role;
  final String roleTitle;
  final String? position;
  final String? department;
  final String? branchName;
  final double? branchLat;
  final double? branchLng;
  final double branchRadiusM;
  final String? phone;
  final String? employeeNo;
  final DateTime? hiredAt;
  final List<String> managedBranches;
  final int teamSize;
  final Set<String> permissions;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.role,
    required this.roleTitle,
    this.position,
    this.department,
    this.branchName,
    this.branchLat,
    this.branchLng,
    this.branchRadiusM = 100,
    this.phone,
    this.employeeNo,
    this.hiredAt,
    this.managedBranches = const [],
    this.teamSize = 0,
    this.permissions = const {},
  });

  bool get isManager => role == UserRole.manager;

  String get initials {
    final p = fullName.trim().split(RegExp(r'\s+'));
    if (p.isEmpty || p.first.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
  }
}
