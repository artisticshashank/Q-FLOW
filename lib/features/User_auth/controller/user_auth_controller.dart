import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/providers/role_provider.dart';
import 'package:q_flow/core/utils.dart';
import 'package:q_flow/features/User_auth/repository/user_auth_repository.dart';
import 'package:q_flow/models/user_model.dart';

final userProvider = StateProvider<UserModel?>((ref) => null);

final userAuthControllerProvider =
    StateNotifierProvider<UserAuthController, bool>(
      (ref) => UserAuthController(
        authRepository: ref.watch(userAuthRepositoryProvider),
        ref: ref,
      ),
    );

final authStateChangeProvider = StreamProvider((ref) {
  final authController = ref.watch(userAuthControllerProvider.notifier);
  return authController.authStateChange;
});

final getUserDataProvider = StreamProvider.family((ref, String uid) {
  final authController = ref.watch(userAuthControllerProvider.notifier);
  return authController.getUserData(uid);
});

class UserAuthController extends StateNotifier<bool> {
  final UserAuthRepository _authRepository;
  final Ref _ref;

  UserAuthController({
    required UserAuthRepository authRepository,
    required Ref ref,
  }) : _authRepository = authRepository,
       _ref = ref,
       super(false);

  Stream<UserModel?> get authStateChange => _authRepository.authStateChange;

  void signUpWithEmailAndPassword(
    BuildContext context,
    String email,
    String password,
    String name,
    String phoneNumber,
  ) async {
    state = true;
    final user = await _authRepository.signUpWithEmailAndPassword(
      email: email,
      password: password,
      name: name,
      phoneNumber: phoneNumber,
    );
    state = false;
    user.fold((l) => showSnackBar(context, l.message), (userModel) {
      _ref.read(userProvider.notifier).update((state) => userModel);
      showSnackBar(
        context,
        'Registration successful! Welcome ${userModel.firstName}',
      );
    });
  }

  void signInWithEmailAndPassword(
    BuildContext context,
    String email,
    String password,
  ) async {
    state = true;
    final user = await _authRepository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    state = false;
    user.fold((l) => showSnackBar(context, l.message), (userModel) {
      _ref.read(userProvider.notifier).update((state) => userModel);
      showSnackBar(
        context,
        'Login successful! Welcome back ${userModel.firstName}',
      );
    });
  }

  Stream<UserModel?> getUserData(String uid) {
    return _authRepository.getUserData(uid);
  }

  void logout(WidgetRef ref) {
    _authRepository.logOut();
    ref.read(selectedRoleProvider.notifier).update((state) => AppRole.none);
  }
}
