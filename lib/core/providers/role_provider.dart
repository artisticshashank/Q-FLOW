import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppRole { user, orgAdmin, none }

final selectedRoleProvider = StateProvider<AppRole>((ref) => AppRole.none);
