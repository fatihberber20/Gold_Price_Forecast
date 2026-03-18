import 'package:flutter/material.dart';

enum RouteStatus { planned, inProgress, completed, cancelled }

class RouteStop {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final int order;
  final bool completed;
  final DateTime? estimatedArrival;
  final DateTime? actualArrival;

  RouteStop({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.order,
    this.completed = false,
    this.estimatedArrival,
    this.actualArrival,
  });
}

class RouteModel {
  final String id;
  final String name;
  final String vehicleId;
  final String driverId;
  final List<RouteStop> stops;
  final RouteStatus status;
  final DateTime scheduledDate;
  final DateTime? startTime;
  final DateTime? endTime;
  final double totalDistance;
  final int estimatedDuration; // dakika cinsinden
  final double fuelConsumption;

  RouteModel({
    required this.id,
    required this.name,
    required this.vehicleId,
    required this.driverId,
    required this.stops,
    required this.status,
    required this.scheduledDate,
    this.startTime,
    this.endTime,
    required this.totalDistance,
    required this.estimatedDuration,
    required this.fuelConsumption,
  });

  Color get statusColor {
    switch (status) {
      case RouteStatus.planned:
        return Colors.blue;
      case RouteStatus.inProgress:
        return Colors.orange;
      case RouteStatus.completed:
        return Colors.green;
      case RouteStatus.cancelled:
        return Colors.red;
    }
  }

  String get statusText {
    switch (status) {
      case RouteStatus.planned:
        return 'Planlandı';
      case RouteStatus.inProgress:
        return 'Devam Ediyor';
      case RouteStatus.completed:
        return 'Tamamlandı';
      case RouteStatus.cancelled:
        return 'İptal Edildi';
    }
  }

  int get completedStops => stops.where((s) => s.completed).length;
  double get progressPercentage =>
      stops.isEmpty ? 0 : (completedStops / stops.length) * 100;
}
