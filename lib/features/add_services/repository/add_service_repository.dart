
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:q_flow/core/constants/firebase_constants.dart';
import 'package:q_flow/core/failure.dart';
import 'package:q_flow/core/providers/firebase_providers.dart';
import 'package:q_flow/core/type_def.dart';
import 'package:q_flow/models/service_model.dart';
import 'package:q_flow/models/shedule_rule.dart';

final addServiceRepositoryProvider = Provider((ref) {
  return AddServiceRepository(firestore: ref.watch(firestoreProvider));
});

class AddServiceRepository {
  final FirebaseFirestore _firestore;
  AddServiceRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  CollectionReference get _services => _firestore.collection(FirebaseConstants.servicesCollection);
  CollectionReference get _scheduleRules => _firestore.collection(FirebaseConstants.scheduleRulesCollection);

  FutureEither<void> addService(ServiceModel service, List<ScheduleRule> scheduleRules) async {
    try {
      final batch = _firestore.batch();
      
      batch.set(_services.doc(service.id), service.toMap());

      for (final rule in scheduleRules) {
        final ruleRef = _scheduleRules.doc(rule.ruleId);
        batch.set(ruleRef, rule.toMap());
      }
      
      await batch.commit();
      return right(null);

    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'A Firebase error occurred.'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<void> updateService(ServiceModel service, List<ScheduleRule> scheduleRules) async {
    try {
      final batch = _firestore.batch();

      batch.update(_services.doc(service.id), service.toMap());

      final oldRulesQuery = await _scheduleRules.where('serviceId', isEqualTo: service.id).get();
      for (final doc in oldRulesQuery.docs) {
        batch.delete(doc.reference);
      }

      for (final rule in scheduleRules) {
        final ruleRef = _scheduleRules.doc(rule.ruleId);
        batch.set(ruleRef, rule.toMap());
      }

      await batch.commit();
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'A Firebase error occurred.'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}