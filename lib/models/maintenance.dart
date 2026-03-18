import 'package:flutter/material.dart';

enum MaintenanceType { oil, tires, brake, filter, battery, general }
enum MaintenanceStatus { scheduled, inProgress, completed, overdue }

class FuelRecord {
  final String id;
  final String vehicleId;
  final double liters;
  final double pricePerLiter;
  final double totalCost;
  final int mileage;
  final DateTime date;
  final String station;

  FuelRecord({
    required this.id,
    required this.vehicleId,
    required this.liters,
    required this.pricePerLiter,
    required this.totalCost,
    required this.mileage,
    required this.date,
    required this.station,
  });
}

class MaintenanceRecord {
  final String id;
  final String vehicleId;
  final MaintenanceType type;
  final MaintenanceStatus status;
  final String description;
  final double cost;
  final int mileageAtService;
  final DateTime scheduledDate;
  final DateTime? completedDate;
  final String serviceCenter;
  final String? notes;

  MaintenanceRecord({
    required this.id,
    required this.vehicleId,
    required this.type,
    required this.status,
    required this.description,
    required this.cost,
    required this.mileageAtService,
    required this.scheduledDate,
    this.completedDate,
    required this.serviceCenter,
    this.notes,
  });

  Color get statusColor {
    switch (status) {
      case MaintenanceStatus.scheduled:
        return Colors.blue;
      case MaintenanceStatus.inProgress:
        return Colors.orange;
      case MaintenanceStatus.completed:
        return Colors.green;
      case MaintenanceStatus.overdue:
        return Colors.red;
    }
  }

  String get statusText {
    switch (status) {
      case MaintenanceStatus.scheduled:
        return 'Planlandı';
      case MaintenanceStatus.inProgress:
        return 'Devam Ediyor';
      case MaintenanceStatus.completed:
        return 'Tamamlandı';
      case MaintenanceStatus.overdue:
        return 'Gecikmiş';
    }
  }

  String get typeText {
    switch (type) {
      case MaintenanceType.oil:
        return 'Yağ Değişimi';
      case MaintenanceType.tires:
        return 'Lastik';
      case MaintenanceType.brake:
        return 'Fren';
      case MaintenanceType.filter:
        return 'Filtre';
      case MaintenanceType.battery:
        return 'Akü';
      case MaintenanceType.general:
        return 'Genel Bakım';
    }
  }

  IconData get typeIcon {
    switch (type) {
      case MaintenanceType.oil:
        return Icons.opacity;
      case MaintenanceType.tires:
        return Icons.tire_repair;
      case MaintenanceType.brake:
        return Icons.warning_amber;
      case MaintenanceType.filter:
        return Icons.air;
      case MaintenanceType.battery:
        return Icons.battery_charging_full;
      case MaintenanceType.general:
        return Icons.build;
    }
  }
}
