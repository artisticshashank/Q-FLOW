import 'package:flutter/material.dart';

class ScheduleRule {
  final String ruleId;
  final String serviceId;
  final String organizationId;
  final int dayOfWeek; // 1=Monday, ..., 7=Sunday
  final TimeOfDay openingTime;
  final TimeOfDay closingTime;

  ScheduleRule({
    required this.ruleId,
    required this.serviceId,
    required this.organizationId,
    required this.dayOfWeek,
    required this.openingTime,
    required this.closingTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'ruleId': ruleId,
      'serviceId': serviceId,
      'organizationId': organizationId,
      'dayOfWeek': dayOfWeek,
      'openingTime': '${openingTime.hour.toString().padLeft(2, '0')}:${openingTime.minute.toString().padLeft(2, '0')}',
      'closingTime': '${closingTime.hour.toString().padLeft(2, '0')}:${closingTime.minute.toString().padLeft(2, '0')}',
    };
  }
}