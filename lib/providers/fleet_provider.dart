import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/vehicle.dart';
import '../models/driver.dart';
import '../models/route_model.dart';
import '../models/maintenance.dart';

class FleetProvider extends ChangeNotifier {
  List<Vehicle> _vehicles = [];
  List<Driver> _drivers = [];
  List<RouteModel> _routes = [];
  List<MaintenanceRecord> _maintenanceRecords = [];
  List<FuelRecord> _fuelRecords = [];
  Timer? _locationUpdateTimer;

  List<Vehicle> get vehicles => _vehicles;
  List<Driver> get drivers => _drivers;
  List<RouteModel> get routes => _routes;
  List<MaintenanceRecord> get maintenanceRecords => _maintenanceRecords;
  List<FuelRecord> get fuelRecords => _fuelRecords;

  int get activeVehicleCount =>
      _vehicles.where((v) => v.status == VehicleStatus.active).length;
  int get driverCount => _drivers.length;
  int get activeRouteCount =>
      _routes.where((r) => r.status == RouteStatus.inProgress).length;
  int get pendingMaintenanceCount => _maintenanceRecords
      .where((m) =>
          m.status == MaintenanceStatus.scheduled ||
          m.status == MaintenanceStatus.overdue)
      .length;

  FleetProvider() {
    _loadSampleData();
    _startLocationUpdates();
  }

  void _loadSampleData() {
    _drivers = [
      Driver(
        id: 'd1',
        name: 'Ahmet Yılmaz',
        phone: '+90 532 111 2233',
        licenseNumber: 'TR-123456',
        licenseClass: 'B',
        licenseExpiry: DateTime(2027, 6, 15),
        assignedVehicleId: 'v1',
        status: DriverStatus.driving,
        totalTrips: 245,
        totalKm: 18450,
        rating: 4.8,
        joinDate: DateTime(2021, 3, 10),
        photoUrl: '',
      ),
      Driver(
        id: 'd2',
        name: 'Mehmet Kaya',
        phone: '+90 533 222 3344',
        licenseNumber: 'TR-234567',
        licenseClass: 'B',
        licenseExpiry: DateTime(2026, 9, 20),
        assignedVehicleId: 'v2',
        status: DriverStatus.available,
        totalTrips: 189,
        totalKm: 14200,
        rating: 4.5,
        joinDate: DateTime(2022, 1, 5),
        photoUrl: '',
      ),
      Driver(
        id: 'd3',
        name: 'Fatma Demir',
        phone: '+90 534 333 4455',
        licenseNumber: 'TR-345678',
        licenseClass: 'B',
        licenseExpiry: DateTime(2025, 12, 1),
        assignedVehicleId: null,
        status: DriverStatus.onLeave,
        totalTrips: 312,
        totalKm: 24600,
        rating: 4.9,
        joinDate: DateTime(2020, 8, 15),
        photoUrl: '',
      ),
      Driver(
        id: 'd4',
        name: 'Ali Çelik',
        phone: '+90 535 444 5566',
        licenseNumber: 'TR-456789',
        licenseClass: 'C',
        licenseExpiry: DateTime(2028, 4, 30),
        assignedVehicleId: 'v3',
        status: DriverStatus.driving,
        totalTrips: 156,
        totalKm: 22100,
        rating: 4.3,
        joinDate: DateTime(2023, 2, 20),
        photoUrl: '',
      ),
    ];

    _vehicles = [
      Vehicle(
        id: 'v1',
        plate: '34 ABC 123',
        brand: 'Ford',
        model: 'Transit',
        year: 2022,
        driverId: 'd1',
        latitude: 41.0082,
        longitude: 28.9784,
        speed: 65,
        fuelLevel: 45,
        fuelCapacity: 80,
        mileage: 45230,
        status: VehicleStatus.active,
        lastUpdate: DateTime.now().subtract(const Duration(minutes: 2)),
        nextMaintenance: DateTime.now().add(const Duration(days: 15)),
      ),
      Vehicle(
        id: 'v2',
        plate: '06 DEF 456',
        brand: 'Mercedes',
        model: 'Sprinter',
        year: 2021,
        driverId: 'd2',
        latitude: 41.0150,
        longitude: 28.9500,
        speed: 0,
        fuelLevel: 62,
        fuelCapacity: 100,
        mileage: 67800,
        status: VehicleStatus.idle,
        lastUpdate: DateTime.now().subtract(const Duration(minutes: 5)),
        nextMaintenance: DateTime.now().add(const Duration(days: 3)),
      ),
      Vehicle(
        id: 'v3',
        plate: '35 GHI 789',
        brand: 'Volkswagen',
        model: 'Crafter',
        year: 2023,
        driverId: 'd4',
        latitude: 41.0250,
        longitude: 29.0100,
        speed: 82,
        fuelLevel: 30,
        fuelCapacity: 90,
        mileage: 12500,
        status: VehicleStatus.active,
        lastUpdate: DateTime.now().subtract(const Duration(seconds: 30)),
        nextMaintenance: DateTime.now().add(const Duration(days: 45)),
      ),
      Vehicle(
        id: 'v4',
        plate: '16 JKL 012',
        brand: 'Renault',
        model: 'Master',
        year: 2020,
        driverId: '',
        latitude: 41.0350,
        longitude: 28.9200,
        speed: 0,
        fuelLevel: 15,
        fuelCapacity: 75,
        mileage: 89400,
        status: VehicleStatus.maintenance,
        lastUpdate: DateTime.now().subtract(const Duration(hours: 2)),
        nextMaintenance: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];

    _routes = [
      RouteModel(
        id: 'r1',
        name: 'İstanbul - Maltepe Dağıtım',
        vehicleId: 'v1',
        driverId: 'd1',
        stops: [
          RouteStop(
            id: 's1',
            name: 'Depo',
            address: 'Kadıköy, İstanbul',
            latitude: 41.0082,
            longitude: 28.9784,
            order: 1,
            completed: true,
          ),
          RouteStop(
            id: 's2',
            name: 'Müşteri A',
            address: 'Maltepe, İstanbul',
            latitude: 40.9345,
            longitude: 29.1315,
            order: 2,
            completed: false,
            estimatedArrival: DateTime.now().add(const Duration(minutes: 35)),
          ),
          RouteStop(
            id: 's3',
            name: 'Müşteri B',
            address: 'Kartal, İstanbul',
            latitude: 40.9090,
            longitude: 29.1903,
            order: 3,
            completed: false,
            estimatedArrival: DateTime.now().add(const Duration(minutes: 65)),
          ),
        ],
        status: RouteStatus.inProgress,
        scheduledDate: DateTime.now(),
        startTime: DateTime.now().subtract(const Duration(hours: 1)),
        totalDistance: 28.5,
        estimatedDuration: 95,
        fuelConsumption: 4.2,
      ),
      RouteModel(
        id: 'r2',
        name: 'Ankara - Çankaya Teslimat',
        vehicleId: 'v3',
        driverId: 'd4',
        stops: [
          RouteStop(
            id: 's4',
            name: 'Merkez Depo',
            address: 'Yenimahalle, Ankara',
            latitude: 39.9334,
            longitude: 32.8597,
            order: 1,
            completed: true,
          ),
          RouteStop(
            id: 's5',
            name: 'Müşteri C',
            address: 'Çankaya, Ankara',
            latitude: 39.9032,
            longitude: 32.8597,
            order: 2,
            completed: false,
          ),
        ],
        status: RouteStatus.inProgress,
        scheduledDate: DateTime.now(),
        startTime: DateTime.now().subtract(const Duration(minutes: 45)),
        totalDistance: 12.3,
        estimatedDuration: 40,
        fuelConsumption: 1.8,
      ),
      RouteModel(
        id: 'r3',
        name: 'İzmir - Karşıyaka Dağıtım',
        vehicleId: 'v2',
        driverId: 'd2',
        stops: [
          RouteStop(
            id: 's6',
            name: 'İzmir Depo',
            address: 'Bornova, İzmir',
            latitude: 38.4682,
            longitude: 27.2177,
            order: 1,
            completed: false,
          ),
          RouteStop(
            id: 's7',
            name: 'Müşteri D',
            address: 'Karşıyaka, İzmir',
            latitude: 38.4565,
            longitude: 27.1185,
            order: 2,
            completed: false,
          ),
        ],
        status: RouteStatus.planned,
        scheduledDate: DateTime.now().add(const Duration(hours: 2)),
        totalDistance: 18.7,
        estimatedDuration: 55,
        fuelConsumption: 2.8,
      ),
    ];

    _maintenanceRecords = [
      MaintenanceRecord(
        id: 'm1',
        vehicleId: 'v4',
        type: MaintenanceType.general,
        status: MaintenanceStatus.inProgress,
        description: 'Yıllık genel bakım',
        cost: 2500,
        mileageAtService: 89400,
        scheduledDate: DateTime.now().subtract(const Duration(days: 2)),
        serviceCenter: 'OtoServis A.Ş.',
      ),
      MaintenanceRecord(
        id: 'm2',
        vehicleId: 'v2',
        type: MaintenanceType.oil,
        status: MaintenanceStatus.scheduled,
        description: 'Motor yağı ve filtre değişimi',
        cost: 850,
        mileageAtService: 70000,
        scheduledDate: DateTime.now().add(const Duration(days: 3)),
        serviceCenter: 'Mercedes Yetkili Servis',
      ),
      MaintenanceRecord(
        id: 'm3',
        vehicleId: 'v1',
        type: MaintenanceType.tires,
        status: MaintenanceStatus.scheduled,
        description: 'Kış lastiği değişimi',
        cost: 3200,
        mileageAtService: 46000,
        scheduledDate: DateTime.now().add(const Duration(days: 15)),
        serviceCenter: 'Lastik Merkezi',
      ),
      MaintenanceRecord(
        id: 'm4',
        vehicleId: 'v3',
        type: MaintenanceType.brake,
        status: MaintenanceStatus.completed,
        description: 'Ön fren balatası değişimi',
        cost: 1200,
        mileageAtService: 12000,
        scheduledDate: DateTime.now().subtract(const Duration(days: 10)),
        completedDate: DateTime.now().subtract(const Duration(days: 9)),
        serviceCenter: 'VW Yetkili Servis',
      ),
    ];

    _fuelRecords = [
      FuelRecord(
        id: 'f1',
        vehicleId: 'v1',
        liters: 45,
        pricePerLiter: 35.50,
        totalCost: 1597.50,
        mileage: 44800,
        date: DateTime.now().subtract(const Duration(days: 3)),
        station: 'BP Kadıköy',
      ),
      FuelRecord(
        id: 'f2',
        vehicleId: 'v2',
        liters: 80,
        pricePerLiter: 35.50,
        totalCost: 2840,
        mileage: 67200,
        date: DateTime.now().subtract(const Duration(days: 1)),
        station: 'Shell Maltepe',
      ),
      FuelRecord(
        id: 'f3',
        vehicleId: 'v3',
        liters: 60,
        pricePerLiter: 35.50,
        totalCost: 2130,
        mileage: 12100,
        date: DateTime.now().subtract(const Duration(days: 2)),
        station: 'Total Ataşehir',
      ),
    ];
  }

  void _startLocationUpdates() {
    _locationUpdateTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _simulateLocationUpdates();
    });
  }

  void _simulateLocationUpdates() {
    final random = Random();
    _vehicles = _vehicles.map((vehicle) {
      if (vehicle.status == VehicleStatus.active) {
        return vehicle.copyWith(
          latitude: vehicle.latitude + (random.nextDouble() - 0.5) * 0.001,
          longitude: vehicle.longitude + (random.nextDouble() - 0.5) * 0.001,
          speed: 40 + random.nextDouble() * 60,
          lastUpdate: DateTime.now(),
        );
      }
      return vehicle;
    }).toList();
    notifyListeners();
  }

  Vehicle? getVehicleById(String id) {
    try {
      return _vehicles.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }

  Driver? getDriverById(String id) {
    try {
      return _drivers.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  List<MaintenanceRecord> getMaintenanceForVehicle(String vehicleId) {
    return _maintenanceRecords.where((m) => m.vehicleId == vehicleId).toList();
  }

  List<FuelRecord> getFuelRecordsForVehicle(String vehicleId) {
    return _fuelRecords.where((f) => f.vehicleId == vehicleId).toList();
  }

  double get totalFuelCost =>
      _fuelRecords.fold(0, (sum, f) => sum + f.totalCost);

  double get totalMaintenanceCost =>
      _maintenanceRecords.fold(0, (sum, m) => sum + m.cost);

  @override
  void dispose() {
    _locationUpdateTimer?.cancel();
    super.dispose();
  }
}
