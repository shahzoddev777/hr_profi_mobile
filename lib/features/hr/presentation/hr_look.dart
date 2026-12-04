import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/entities/hr_record.dart';
import '../domain/entities/hr_section.dart';

/// HR modullarining ko'rinishi: ikonka, rang va bo'sh holat matni.
extension HrSectionLook on HrSection {
  IconData get icon => switch (this) {
        HrSection.strategy => Icons.track_changes_rounded,
        HrSection.policies => Icons.balance_rounded,
        HrSection.duties => Icons.assignment_ind_outlined,
        HrSection.orders => Icons.gavel_rounded,
        HrSection.contracts => Icons.handshake_outlined,
        HrSection.leaves => Icons.beach_access_outlined,
        HrSection.vacancies => Icons.campaign_outlined,
        HrSection.candidates => Icons.person_search_outlined,
        HrSection.interviews => Icons.forum_outlined,
        HrSection.newcomers => Icons.person_add_alt_1_outlined,
        HrSection.adaptation => Icons.route_outlined,
        HrSection.trainings => Icons.school_outlined,
        HrSection.assessments => Icons.workspace_premium_outlined,
      };

  Color get color => switch (this) {
        HrSection.strategy => const Color(0xFFDB2777),
        HrSection.policies || HrSection.duties => Tokens.violet,
        HrSection.orders ||
        HrSection.contracts ||
        HrSection.leaves =>
          Tokens.info,
        HrSection.vacancies ||
        HrSection.candidates ||
        HrSection.interviews =>
          const Color(0xFFEA580C),
        HrSection.newcomers || HrSection.adaptation => const Color(0xFF0891B2),
        HrSection.trainings || HrSection.assessments => Tokens.success,
      };

  String get emptyText => switch (this) {
        HrSection.vacancies => "Ochiq vakansiya yo'q",
        HrSection.candidates => "Nomzodlar hali yo'q",
        HrSection.interviews => "Rejalashtirilgan suhbat yo'q",
        HrSection.leaves => "Ta'til yozuvlari yo'q",
        _ => "Hozircha ma'lumot yo'q",
      };
}

extension HrToneColor on HrTone {
  Color get color => switch (this) {
        HrTone.success => Tokens.success,
        HrTone.warning => Tokens.warning,
        HrTone.danger => Tokens.danger,
        HrTone.info => Tokens.info,
        HrTone.neutral => Tokens.inkSoft,
      };
}
