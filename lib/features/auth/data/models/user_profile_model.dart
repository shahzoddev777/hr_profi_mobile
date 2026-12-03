import '../../../../core/utils/json.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/user_role.dart';

class UserProfileModel {
  static const _managerRoles = {
    'founder',
    'hrd',
    'hr',
    'hr_manager',
    'coordinator',
    'manager',
    'head',
    'auditor'
  };

  static UserProfile fromJson(Map<String, dynamic> j) {
    final emp = j['employee'] is Map ? asJsonMap(j['employee']) : j;
    final br = asJsonMap(emp['branch']);
    final perms =
        ((j['permissions'] as List?) ?? const []).map((e) => '$e').toSet();
    final roles = ((j['roles'] as List?) ?? const [])
        .map((e) => e is Map ? '${e['code'] ?? e['name']}' : '$e')
        .map((e) => e.toLowerCase())
        .toList();
    final isManager = roles.any(_managerRoles.contains) ||
        perms.any((p) =>
            p == '*' ||
            p.startsWith('attendance.manage') ||
            p.startsWith('tasks.manage') ||
            p.startsWith('employees.read'));
    return UserProfile(
      id: (pick<num>(j, ['id']) ?? 0).toInt(),
      fullName: pick<String>(emp, ['full_name', 'name']) ??
          pick<String>(j, ['full_name', 'username', 'login']) ??
          '',
      role: isManager ? UserRole.manager : UserRole.employee,
      roleTitle: pick<String>(j, ['role_title']) ??
          (roles.isNotEmpty ? roles.first : (isManager ? 'Rahbar' : 'Xodim')),
      position: pick<String>(emp, ['position_name', 'position']),
      department: pick<String>(emp, ['department_name', 'department']),
      branchName:
          pick<String>(br, ['name']) ?? pick<String>(emp, ['branch_name']),
      branchLat: pick<num>(br, ['lat', 'latitude'])?.toDouble(),
      branchLng: pick<num>(br, ['lng', 'lon', 'longitude'])?.toDouble(),
      branchRadiusM:
          (pick<num>(br, ['radius', 'radius_m', 'geofence_radius']) ?? 100)
              .toDouble(),
      phone: pick<String>(emp, ['phone']),
      employeeNo: pick<String>(emp, ['employee_no']),
      hiredAt: jsonDate(emp['hired_at'] ?? emp['hire_date']),
      managedBranches: ((j['managed_branches'] as List?) ?? const [])
          .map((e) => e is Map ? '${e['name']}' : '$e')
          .toList(),
      teamSize: (pick<num>(j, ['team_size']) ?? 0).toInt(),
      permissions: perms,
    );
  }
}
