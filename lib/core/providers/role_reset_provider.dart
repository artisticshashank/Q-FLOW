import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/providers/role_provider.dart';

final roleResetProvider = Provider((ref) {
  return () {
    ref.read(selectedRoleProvider.notifier).state = AppRole.none;
  };
});
