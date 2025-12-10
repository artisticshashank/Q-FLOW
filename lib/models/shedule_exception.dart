import 'package:flutter/material.dart';

class ScheduleException {
  final String exceptionId;
  final String serviceId;
  final DateTime date;
  final bool isClosed;
  final TimeOfDay? openingTime;
  final TimeOfDay? closingTime;

  ScheduleException({
    required this.exceptionId,
    required this.serviceId,
    required this.date,
    required this.isClosed,
    this.openingTime,
    this.closingTime,
  });

   factory ScheduleException.fromJson(Map<String, dynamic> json) {
    return ScheduleException(
      exceptionId: json['exception_id'],
      serviceId: json['service_id'],
      date: DateTime.parse(json['date']),
      isClosed: json['is_closed'],
      openingTime: json['opening_time'] != null ? TimeOfDay(hour: int.parse(json['opening_time'].split(':')[0]), minute: int.parse(json['opening_time'].split(':')[1])) : null,
      closingTime: json['closing_time'] != null ? TimeOfDay(hour: int.parse(json['closing_time'].split(':')[0]), minute: int.parse(json['closing_time'].split(':')[1])) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exception_id': exceptionId,
      'service_id': serviceId,
      'date': "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
      'is_closed': isClosed,
      'opening_time': openingTime != null ? '${openingTime!.hour.toString().padLeft(2, '0')}:${openingTime!.minute.toString().padLeft(2, '0')}' : null,
      'closing_time': closingTime != null ? '${closingTime!.hour.toString().padLeft(2, '0')}:${closingTime!.minute.toString().padLeft(2, '0')}' : null,
    };
  }
}
