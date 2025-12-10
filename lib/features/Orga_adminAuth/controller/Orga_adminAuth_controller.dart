import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/utils.dart';
import 'package:q_flow/features/Orga_adminAuth/repository/Orga_adminAuth_repository.dart';

import 'package:q_flow/models/orgaAdmin_model.dart';
import 'package:q_flow/core/providers/role_provider.dart';

final OrgAdminProvider = StateProvider<OrgAdmin?>((ref) => null);

final orgaAdminAuthControllerProvider =
    StateNotifierProvider<OrgaAdminAuthController, bool>((ref) {
      return OrgaAdminAuthController(
        orgaAdminAuthRepository: ref.watch(orgaAdminAuthRepositoryProvider),
        ref: ref,
      );
    });

final OrgadminAuthStateChangeProvider = StreamProvider((ref) {
  final adminAuthController = ref.watch(
    orgaAdminAuthControllerProvider.notifier,
  );
  return adminAuthController.adminAuthStateChange;
});

final getorgaAdminDataProvider = StreamProvider.family((ref, String uid) {
  final adminAuthController = ref.watch(
    orgaAdminAuthControllerProvider.notifier,
  );
  return adminAuthController.getOrgAdminData(uid);
});

class OrgaAdminAuthController extends StateNotifier<bool> {
  final OrgaAdminAuthRepository _orgaAdminAuthRepository;
  final Ref _ref;

  OrgaAdminAuthController({
    required OrgaAdminAuthRepository orgaAdminAuthRepository,
    required Ref ref,
  }) : _orgaAdminAuthRepository = orgaAdminAuthRepository,
       _ref = ref,
       super(false); // loading state

  Stream<OrgAdmin?> get adminAuthStateChange {

    return _orgaAdminAuthRepository.adminAuthStateChange;
  }

  Stream<OrgAdmin?> getOrgAdminData(String uid) {
    return _orgaAdminAuthRepository.getOrgaAdminData(uid);
  }

  void signUp({
    required BuildContext context,
    required String firstName,
    required String lastName,
    required String workEmail,
    required String password,
    // Organization
    required String organizationName,
    String? organizationDescription,
    required String organizationCategory,
    required String publicContactPhone,
    required String publicContactEmail,
    // Address
    required String streetLine1,
    String? streetLine2,
    required String city,
    required String stateName,
    required String postalCode,
    required String country,
  }) async {
    state = true;
    final result = await _orgaAdminAuthRepository.signUp(
      firstName: firstName,
      lastName: lastName,
      workEmail: workEmail,
      password: password,
      organizationName: organizationName,
      organizationDescription: organizationDescription,
      organizationCategory: organizationCategory,
      publicContactPhone: publicContactPhone,
      publicContactEmail: publicContactEmail,
      streetLine1: streetLine1,
      streetLine2: streetLine2,
      city: city,
      state: stateName,
      postalCode: postalCode,
      country: country,
    );
    state = false;

    result.fold((l) => showSnackBar(context, l.message), (r) {
      (OrgAdmin) =>
          _ref.read(OrgAdminProvider.notifier).update((state) => OrgAdmin);
     
      showSnackBar(context, 'Registration successful! Welcome ${r.firstName}');
      // Navigate to dashboard
      Navigator.of(context).pop(); // Pop the wizard
    });
  }

  void logIn({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    state = true;
    final result = await _orgaAdminAuthRepository.logIn(
      email: email,
      password: password,
    );
    state = false;

    result.fold((l) => showSnackBar(context, l.message), (r) {
      (OrgAdmin) =>
          _ref.read(OrgAdminProvider.notifier).update((state) => OrgAdmin);
      showSnackBar(context, 'Login successful! Welcome back ${r.firstName}');
      // Navigate to dashboard
    });
  }

  void logout(WidgetRef ref) {
    _orgaAdminAuthRepository.logOut();
    ref.read(selectedRoleProvider.notifier).update((state) => AppRole.none);
  }
}
