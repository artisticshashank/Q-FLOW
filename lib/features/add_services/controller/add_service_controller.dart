
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/utils.dart';
import 'package:q_flow/features/Orga_admin_dashboard/controller/orga_admin_dashboard_controller.dart';
import 'package:q_flow/features/add_services/repository/add_service_repository.dart';
import 'package:q_flow/models/service_model.dart';
import 'package:q_flow/models/shedule_rule.dart';
import 'package:uuid/uuid.dart';

final addServiceProvider = StateNotifierProvider<AddServiceController, bool>((ref) {
  final addServiceRepository = ref.watch(addServiceRepositoryProvider);
  return AddServiceController(
    addServiceRepository: addServiceRepository,
    ref: ref,
  );
});

class AddServiceController extends StateNotifier<bool> {
  final AddServiceRepository _addServiceRepository;
  final Ref _ref;

  AddServiceController({
    required AddServiceRepository addServiceRepository,
    required Ref ref,
  })  : _addServiceRepository = addServiceRepository,
        _ref = ref,
        super(false);

  void addService({
    required BuildContext context,
    required String name,
    required String description,
    required String category,
    required double price,
    required int duration,
    required String priceType,
    required int capacity,
    required int bufferTime,
    required bool isActive,
    required String imageUrl,
    required String cancellationPolicy,
    required int advanceBookingHours,
    required bool allowWaitlist,
    required bool requireDeposit,
    required List<String> tags,
    required List<ScheduleRule> scheduleRules,
    required VoidCallback onSuccess,
  }) async {
    state = true;
    final organization = _ref.read(organizationProvider);
    if (organization == null) {
      showSnackBar(context, "Error: Could not find organization details.");
      state = false;
      return;
    }

    final serviceId = const Uuid().v4();
    final ServiceModel service = ServiceModel(
      id: serviceId,
      organizationId: organization.organizationId,
      name: name,
      description: description,
      category: category,
      price: price,
      duration: duration,
      priceType: priceType,
      capacity: capacity,
      bufferTime: bufferTime,
      isActive: isActive,
      imageUrl: imageUrl,
      cancellationPolicy: cancellationPolicy,
      advanceBookingHours: advanceBookingHours,
      allowWaitlist: allowWaitlist,
      requireDeposit: requireDeposit,
      tags: tags,
    );
    
    final linkedScheduleRules = scheduleRules.map((rule) => ScheduleRule(
      ruleId: rule.ruleId,
      serviceId: service.id,
      organizationId: rule.organizationId,
      dayOfWeek: rule.dayOfWeek,
      openingTime: rule.openingTime,
      closingTime: rule.closingTime,
    )).toList();

    final res = await _addServiceRepository.addService(service, linkedScheduleRules);
    state = false;
    res.fold(
      (l) => showSnackBar(context, l.message),
      (r) => onSuccess(),
    );
  }

  void editService({
    required BuildContext context,
    required ServiceModel existingService,
    required String name,
    required String description,
    required String category,
    required double price,
    required int duration,
    required String priceType,
    required int capacity,
    required int bufferTime,
    required bool isActive,
    required String imageUrl,
    required String cancellationPolicy,
    required int advanceBookingHours,
    required bool allowWaitlist,
    required bool requireDeposit,
    required List<String> tags,
    required List<ScheduleRule> scheduleRules,
    required VoidCallback onSuccess,
  }) async {
    state = true;
    final organization = _ref.read(organizationProvider);
    if (organization == null) {
      showSnackBar(context, "Error: Could not find organization details.");
      state = false;
      return;
    }

    final ServiceModel updatedService = ServiceModel(
      id: existingService.id,
      organizationId: organization.organizationId,
      name: name,
      description: description,
      category: category,
      price: price,
      duration: duration,
      priceType: priceType,
      capacity: capacity,
      bufferTime: bufferTime,
      isActive: isActive,
      imageUrl: imageUrl,
      cancellationPolicy: cancellationPolicy,
      advanceBookingHours: advanceBookingHours,
      allowWaitlist: allowWaitlist,
      requireDeposit: requireDeposit,
      tags: tags,
    );

    final linkedScheduleRules = scheduleRules.map((rule) => ScheduleRule(
      ruleId: rule.ruleId,
      serviceId: updatedService.id,
      organizationId: rule.organizationId,
      dayOfWeek: rule.dayOfWeek,
      openingTime: rule.openingTime,
      closingTime: rule.closingTime,
    )).toList();

    final res = await _addServiceRepository.updateService(updatedService, linkedScheduleRules);
    state = false;
    res.fold(
      (l) => showSnackBar(context, l.message),
      (r) => onSuccess(),
    );
  }
}