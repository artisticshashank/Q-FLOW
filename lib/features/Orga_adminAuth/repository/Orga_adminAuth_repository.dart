import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:q_flow/core/constants/firebase_constants.dart';
import 'package:q_flow/core/constants/organization_categories.dart'; // 1. IMPORT your static category list
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/core/failure.dart';
import 'package:q_flow/core/providers/firebase_providers.dart';
import 'package:q_flow/core/type_def.dart';
import 'package:q_flow/models/address_model.dart';
import 'package:q_flow/models/orgaAdmin_model.dart';
import 'package:q_flow/models/organization_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

final orgaAdminAuthRepositoryProvider = Provider((ref) {
  return OrgaAdminAuthRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(authProvider),
  );
});

class OrgaAdminAuthRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  OrgaAdminAuthRepository({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  CollectionReference get _orgadmin =>
      _firestore.collection(FirebaseConstants.orgaAdminsCollection);
  CollectionReference get _organizations =>
      _firestore.collection(FirebaseConstants.organizationsCollection);
  CollectionReference get _addresses =>
      _firestore.collection(FirebaseConstants.addressesCollection);

  // Note: You don't need a collection reference for the static category list

  // Simplified and more robust auth state stream
  Stream<OrgAdmin?> get adminAuthStateChange {
    return _auth.authStateChanges().asyncMap((firebaseUser) {
      if (firebaseUser == null) {
        return null; // User is logged out
      }
      try {
        // Fetch the corresponding document from Firestore
        return getOrgaAdminData(firebaseUser.uid).first;
      } catch (e) {
        return null; // Handle error case, e.g., user deleted from Firestore but not Auth
      }
    });
  }

  Stream<OrgAdmin?> getOrgaAdminData(String uid) {
    return _orgadmin.doc(uid).snapshots().map((event) {
      final data = event.data();
      if (data != null) {
        return OrgAdmin.fromMap(data as Map<String, dynamic>);
      }
      return null;
    });
  }
  
  Future<void> storeOrganizeUid(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('Organize_uid', uid);
  }

  FutureEither<OrgAdmin> signUp({
    required String firstName,
    required String lastName,
    required String workEmail,
    required String password,
    // Organization
    required String organizationName,
    String? organizationDescription,
    required String organizationCategory, // The category NAME (String) is passed from the UI
    required String publicContactPhone,
    required String publicContactEmail,
    // Address
    required String streetLine1,
    String? streetLine2,
    required String city,
    required String state,
    required String postalCode,
    required String country,
  }) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: workEmail,
        password: password,
      );

      final orgAdminUser = cred.user;
      if (orgAdminUser == null) {
        throw 'User creation failed';
      }

      // 2. USE a random v4 UUID for better uniqueness
      var addressId = const Uuid().v4();
      var organizationId = const Uuid().v4();

      // 3. CORRECTLY get the categoryId from the static list
      final int categoryId = OrganizationCategories.categories.indexOf(organizationCategory);
      if (categoryId == -1) {
        // This is a safeguard in case an invalid category name is passed
        throw 'Invalid category selected';
      }

      final address = Address(
        addressId: addressId,
        streetLine1: streetLine1,
        streetLine2: streetLine2,
        city: city,
        state: state,
        postalCode: postalCode,
        country: country,
        latitude: 0.0,
        longitude: 0.0,
      );

      final organization = Organization(
        organizationId: organizationId,
        name: organizationName,
        description: organizationDescription,
        categoryId: categoryId, // 4. PASS the correct integer ID
        addressId: addressId,
        contactEmail: publicContactEmail,
        contactPhone: publicContactPhone,
        averageRating: 0,
        isVerified: false,
        status: OrgStatus.active, // Set to active by default
        createdAt: DateTime.now(),
      );

      final orgAdmin = OrgAdmin(
        orgAdminId: orgAdminUser.uid,
        firstName: firstName,
        lastName: lastName,
        email: workEmail,
        organizationId: organizationId,
        isActive: true,
        role: AdminRole.owner,
        createdAt: DateTime.now(),
      );

      // 5. USE a WriteBatch for a safe, atomic operation
      final batch = _firestore.batch();

      batch.set(_addresses.doc(addressId), address.toMap());
      batch.set(_organizations.doc(organizationId), organization.toMap());
      batch.set(_orgadmin.doc(orgAdminUser.uid), orgAdmin.toMap());

      await batch.commit(); // This commits all three writes at once

      await storeOrganizeUid(organizationId);

      return right(orgAdmin);
    } on FirebaseAuthException catch (e) {
      return left(Failure(e.message ?? 'Firebase Auth Error'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<OrgAdmin> logIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user == null) {
        throw 'Login failed';
      }
      
      // Fetch user data after successful login
      final orgAdmin = await getOrgaAdminData(user.uid).first;
      if (orgAdmin == null) {
        return left(Failure('Admin data not found.'));
      }
      await storeOrganizeUid(orgAdmin.organizationId);
      return right(orgAdmin);

    } on FirebaseAuthException catch (e) {
      return left(Failure(e.message ?? 'Invalid credentials'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  void logOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('Organize_uid');
    await prefs.remove('');
    await _auth.signOut();
    
  }
}