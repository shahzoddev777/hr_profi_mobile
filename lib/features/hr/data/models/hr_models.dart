import '../../../../core/utils/json.dart';
import '../../domain/entities/hr_record.dart';
import '../../domain/entities/org_unit.dart';

/// JSON → entity. Maydon nomlari TAXMIN: API ma'lumoti kelgach shu yerda moslanadi.
class HrRecordModel {
  static HrRecord fromJson(Map<String, dynamic> j) {
    final rawFields = asJsonMap(j['fields'] ?? j['meta']);
    return HrRecord(
      id: (pick<num>(j, ['id']) ?? 0).toInt(),
      title: pick<String>(j, ['title', 'name']) ?? '—',
      subtitle: pick<String>(j, ['subtitle', 'description', 'position']),
      status: pick<String>(j, ['status_label', 'status']),
      tone: _tone(pick<String>(j, ['tone', 'status'])),
      date: jsonDate(j['date'] ?? j['created_at']),
      progress: pick<num>(j, ['progress'])?.toDouble().clamp(0.0, 1.0),
      body: pick<String>(j, ['body', 'content', 'text']),
      fields: {
        for (final e in rawFields.entries)
          if (e.value != null) e.key: '${e.value}'
      },
    );
  }

  static HrTone _tone(String? s) => switch (s) {
        'success' || 'active' || 'approved' || 'done' => HrTone.success,
        'warning' || 'pending' || 'in_progress' => HrTone.warning,
        'danger' || 'rejected' || 'overdue' => HrTone.danger,
        'info' || 'new' => HrTone.info,
        _ => HrTone.neutral,
      };
}

class OrgUnitModel {
  static OrgUnit fromJson(Map<String, dynamic> j) => OrgUnit(
        id: (pick<num>(j, ['id']) ?? 0).toInt(),
        name: pick<String>(j, ['name', 'title']) ?? '—',
        head: pick<String>(j, ['head', 'head_name']),
        headPosition: pick<String>(j, ['head_position']),
        staffCount: (pick<num>(j, ['staff_count', 'staff']) ?? 0).toInt(),
        children: [
          for (final c in (j['children'] as List? ?? const []))
            fromJson(asJsonMap(c))
        ],
      );
}

class BranchLocationModel {
  static BranchLocation fromJson(Map<String, dynamic> j) => BranchLocation(
        id: (pick<num>(j, ['id']) ?? 0).toInt(),
        name: pick<String>(j, ['name', 'title']) ?? '—',
        address: pick<String>(j, ['address']) ?? '',
        lat: pick<num>(j, ['lat', 'latitude'])?.toDouble(),
        lng: pick<num>(j, ['lng', 'longitude'])?.toDouble(),
        radiusM: (pick<num>(j, ['radius_m', 'radius']) ?? 100).toDouble(),
        manager: pick<String>(j, ['manager', 'manager_name']),
        phone: pick<String>(j, ['phone']),
        workHours: pick<String>(j, ['work_hours']),
        staffCount: (pick<num>(j, ['staff_count']) ?? 0).toInt(),
        presentToday: (pick<num>(j, ['present_today']) ?? 0).toInt(),
      );
}
