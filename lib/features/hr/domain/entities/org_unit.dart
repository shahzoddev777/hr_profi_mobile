/// Tashkiliy tuzilma tuguni: bo'lim / filial / guruh.
class OrgUnit {
  final int id;
  final String name;
  final String? head;
  final String? headPosition;
  final int staffCount;
  final List<OrgUnit> children;

  const OrgUnit({
    required this.id,
    required this.name,
    this.head,
    this.headPosition,
    this.staffCount = 0,
    this.children = const [],
  });

  /// O'zi va barcha ichki bo'linmalardagi xodimlar soni.
  int get totalStaff =>
      staffCount + children.fold<int>(0, (a, c) => a + c.totalStaff);
}

/// Filial: joylashuv va aloqa.
class BranchLocation {
  final int id;
  final String name;
  final String address;
  final double? lat;
  final double? lng;
  final double radiusM;
  final String? manager;
  final String? phone;
  final String? workHours;
  final int staffCount;
  final int presentToday;

  const BranchLocation({
    required this.id,
    required this.name,
    required this.address,
    this.lat,
    this.lng,
    this.radiusM = 100,
    this.manager,
    this.phone,
    this.workHours,
    this.staffCount = 0,
    this.presentToday = 0,
  });
}
