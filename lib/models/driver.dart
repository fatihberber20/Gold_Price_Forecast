import 'package:flutter/material.dart';

enum DriverStatus { available, driving, offDuty, onLeave }

class Driver {
  final String id;
  final String name;
  final String phone;
  final String licenseNumber;
  final String licenseClass;
  final DateTime licenseExpiry;
  final String? assignedVehicleId;
  final DriverStatus status;
  final int totalTrips;
  final double totalKm;
  final double rating;
  final DateTime joinDate;
  final String photoUrl;

  Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.licenseNumber,
    required this.licenseClass,
    required this.licenseExpiry,
    this.assignedVehicleId,
    required this.status,
    required this.totalTrips,
    required this.totalKm,
    required this.rating,
    required this.joinDate,
    required this.photoUrl,
  });

  Color get statusColor {
    switch (status) {
      case DriverStatus.available:
        return Colors.green;
      case DriverStatus.driving:
        return Colors.blue;
      case DriverStatus.offDuty:
        return Colors.orange;
      case DriverStatus.onLeave:
        return Colors.grey;
    }
  }

  String get statusText {
    switch (status) {
      case DriverStatus.available:
        return 'Müsait';
      case DriverStatus.driving:
        return 'Sürüyor';
      case DriverStatus.offDuty:
        return 'Görev Dışı';
      case DriverStatus.onLeave:
        return 'İzinde';
    }
  }

  bool get isLicenseValid => licenseExpiry.isAfter(DateTime.now());

  Driver copyWith({
    String? assignedVehicleId,
    DriverStatus? status,
    int? totalTrips,
    double? totalKm,
  }) {
    return Driver(
      id: id,
      name: name,
      phone: phone,
      licenseNumber: licenseNumber,
      licenseClass: licenseClass,
      licenseExpiry: licenseExpiry,
      assignedVehicleId: assignedVehicleId ?? this.assignedVehicleId,
      status: status ?? this.status,
      totalTrips: totalTrips ?? this.totalTrips,
      totalKm: totalKm ?? this.totalKm,
      rating: rating,
      joinDate: joinDate,
      photoUrl: photoUrl,
    );
  }
}
