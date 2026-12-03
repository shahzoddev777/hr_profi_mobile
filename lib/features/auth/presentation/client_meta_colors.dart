import 'package:flutter/material.dart';

import '../domain/entities/client_meta.dart';

extension ClientMetaColors on ClientMeta {
  Color get primary => Color(primaryArgb);
  Color get accent => Color(accentArgb);
}
