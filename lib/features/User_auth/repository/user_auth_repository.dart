import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:q_flow/core/constants/firebase_constants.dart';
import 'package:q_flow/core/failure.dart';
import 'package:q_flow/core/providers/firebase_providers.dart';
import 'package:q_flow/core/type_def.dart';
import 'package:q_flow/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

final userAuthRepositoryProvider = Provider(
  (ref) => UserAuthRepository(
    firestore: ref.read(firestoreProvider),
    auth: ref.read(authProvider),
  ),
);

class UserAuthRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  UserAuthRepository({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _auth = auth,
        _firestore = firestore;

  CollectionReference get _users =>
      _firestore.collection(FirebaseConstants.usersCollection);

  Stream<UserModel?> get authStateChange {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser != null) {
        try {
          final user = await getUserData(firebaseUser.uid).first;
          await storeUid(user.userId);
          return user;
        } catch (e) {
          return null;
        }
      } else {
        final prefs = await SharedPreferences.getInstance();
        final uid = prefs.getString('uid');
        if (uid != null) {
          try {
            final user = await getUserData(uid).first;
            return user;
          } catch (e) {
            return null;
          }
        }
      }
      return null;
    });
  }

  Future<void> storeUid(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('uid', uid);
  }

  FutureEither<UserModel> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phoneNumber,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      UserModel userModel = UserModel(
        userId: userCredential.user!.uid,
        firstName: name,
        email: email,
        phoneNumber: phoneNumber,
        createdAt: DateTime.now(),
      );

      await _users.doc(userCredential.user!.uid).set(userModel.toJson());
      await storeUid(userModel.userId);
      return right(userModel);
    } on FirebaseAuthException catch (e) {
      return left(Failure(e.message!));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(email: email, password: password);

      final user = await getUserData(userCredential.user!.uid).first;
      await storeUid(user.userId);
      return right(user);
    } on FirebaseAuthException catch (e) {
      return left(Failure(e.message!));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  Stream<UserModel> getUserData(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        throw Exception(
          'User document for uid $uid does not exist or is empty.',
        );
      }
      return UserModel.fromJson(snapshot.data() as Map<String, dynamic>);
    });
  }

  void logOut() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('uid');
  }
}
