import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/constants/firebase_constants.dart';
import 'package:q_flow/core/providers/firebase_providers.dart';
import 'package:q_flow/models/address_model.dart';
import 'package:q_flow/models/category_model.dart';
import 'package:q_flow/models/organization_model.dart';
import 'package:q_flow/models/service_model.dart';

final organizationSearchRepositoryProvider = Provider((ref) {
  return OrganizationSearchRepository(firestore: ref.watch(firestoreProvider));
});

class OrganizationSearchRepository {
  final FirebaseFirestore _firestore;
  OrganizationSearchRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  CollectionReference get _organizations => _firestore.collection(FirebaseConstants.organizationsCollection);
  CollectionReference get _categories => _firestore.collection(FirebaseConstants.categoriesCollection);
  CollectionReference get _services => _firestore.collection(FirebaseConstants.servicesCollection);


   
  Stream<Organization> getOrganizationById(String organizationId) {
    return _organizations.doc(organizationId).snapshots().asyncMap((doc) async {
      final orgData = doc.data() as Map<String, dynamic>;
      final organization = Organization.fromMap(orgData);

      if (organization.addressId.isNotEmpty) {
        final addressDoc = await _firestore.collection(FirebaseConstants.addressesCollection).doc(organization.addressId).get();
        if (addressDoc.exists) {
          final addressData = addressDoc.data() as Map<String, dynamic>;
          return organization.copyWith(address: Address.fromMap(addressData));
        }
      }
      return organization;
    });
  }


  Stream<List<Organization>> getOrganizations() {
    return _organizations.snapshots().asyncMap((snapshot) async {
      final organizations = <Organization>[];
      for (var doc in snapshot.docs) {
        final orgData = doc.data() as Map<String, dynamic>;
        final organization = Organization.fromMap(orgData);

        if (organization.addressId.isNotEmpty) {
          final addressDoc = await _firestore.collection(FirebaseConstants.addressesCollection).doc(organization.addressId).get();
          if (addressDoc.exists) {
            final addressData = addressDoc.data() as Map<String, dynamic>;
            organizations.add(organization.copyWith(address: Address.fromMap(addressData)));
            continue;
          }
        }
        organizations.add(organization);
      }
      return organizations;
    });
  }

  Stream<List<Category>> getCategories() {
    return _categories.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Category.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  Stream<List<ServiceModel>> getServicesForOrganization(String organizationId) {
    return _services
        .where('organizationId', isEqualTo: organizationId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ServiceModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}