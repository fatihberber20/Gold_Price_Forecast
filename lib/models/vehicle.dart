import 'package:flutter/material.dart';

enum VehicleStatus { active, idle, maintenance, offline }

class Vehicle {
  final String id;
  final String plate;
  final String brand;
  final String model;
  final int year;
  final String driverId;
  final double latitude;
  final double longitude;
  final double speed;
  final double fuelLevel;
  final double fuelCapacity;
  final int mileage;
  final VehicleStatus status;
  final DateTime lastUpdate;
  final DateTime nextMaintenance;

  Vehicle({
    required this.id,
    required this.plate,
    required this.brand,
    required this.model,
    required this.year,
    required this.driverId,
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.fuelLevel,
    required this.fuelCapacity,
    required this.mileage,
    required this.status,
    required this.lastUpdate,
    required this.nextMaintenance,
  });

  double get fuelPercentage => (fuelLevel / fuelCapacity) * 100;

  Color get statusColor {
    switch (status) {
      case VehicleStatus.active:
        return Colors.green;
      case VehicleStatus.idle:
        return Colors.orange;
      case VehicleStatus.maintenance:
        return Colors.red;
      case VehicleStatus.offline:
        return Colors.grey;
    }
  }

  String get statusText {
    switch (status) {
      case VehicleStatus.active:
        return 'Aktif';
      case VehicleStatus.idle:
        return 'Boşta';
      case VehicleStatus.maintenance:
        return 'Bakımda';
      case VehicleStatus.offline:
        return 'Çevrimdışı';
    }
  }

  Vehicle copyWith({
    double? latitude,
    double? longitude,
    double? speed,
    double? fuelLevel,
    int? mileage,
    VehicleStatus? status,
    DateTime? lastUpdate,
    String? driverId,
  }) {
    return Vehicle(
      id: id,
      plate: plate,
      brand: brand,
      model: model,
      year: year,
      driverId: driverId ?? this.driverId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      speed: speed ?? this.speed,
      fuelLevel: fuelLevel ?? this.fuelLevel,
      fuelCapacity: fuelCapacity,
      mileage: mileage ?? this.mileage,
      status: status ?? this.status,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      nextMaintenance: nextMaintenance,
    );
  }
}
