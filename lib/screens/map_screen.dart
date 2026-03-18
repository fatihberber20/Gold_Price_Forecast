import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fleet_provider.dart';
import '../models/vehicle.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Vehicle? _selectedVehicle;
  String _filterStatus = 'Tümü';

  final List<String> _filterOptions = ['Tümü', 'Aktif', 'Boşta', 'Bakımda'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A237E),
        title: const Text('Harita', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<FleetProvider>(
        builder: (context, provider, _) {
          final filteredVehicles = _filterStatus == 'Tümü'
              ? provider.vehicles
              : provider.vehicles.where((v) {
                  switch (_filterStatus) {
                    case 'Aktif':
                      return v.status == VehicleStatus.active;
                    case 'Boşta':
                      return v.status == VehicleStatus.idle;
                    case 'Bakımda':
                      return v.status == VehicleStatus.maintenance;
                    default:
                      return true;
                  }
                }).toList();

          return Column(
            children: [
              // Filtre Butonları
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Row(
                  children: _filterOptions.map((option) {
                    final isSelected = _filterStatus == option;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(option),
                        selected: isSelected,
                        onSelected: (_) => setState(() => _filterStatus = option),
                        selectedColor: const Color(0xFF1A237E),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Harita Simülasyonu
              Expanded(
                child: Stack(
                  children: [
                    // Harita arka planı (simülasyon)
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFE8F5E9), Color(0xFFE3F2FD)],
                        ),
                      ),
                      child: CustomPaint(
                        painter: _MapGridPainter(),
                        child: Stack(
                          children: filteredVehicles.map((vehicle) {
                            final x = (vehicle.longitude - 28.0) / 2.0;
                            final y = 1.0 - (vehicle.latitude - 40.5) / 1.5;
                            return Positioned(
                              left: MediaQuery.of(context).size.width * x.clamp(0.05, 0.95),
                              top: (MediaQuery.of(context).size.height * 0.5) *
                                  y.clamp(0.05, 0.95),
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _selectedVehicle = _selectedVehicle?.id == vehicle.id
                                      ? null
                                      : vehicle;
                                }),
                                child: _VehicleMarker(vehicle: vehicle),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    // Seçili araç bilgi kartı
                    if (_selectedVehicle != null)
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: _VehicleInfoCard(
                          vehicle: _selectedVehicle!,
                          driver: provider.getDriverById(_selectedVehicle!.driverId),
                          onClose: () => setState(() => _selectedVehicle = null),
                        ),
                      ),

                    // Araç sayısı bilgisi
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.directions_car, size: 16, color: Color(0xFF1A237E)),
                            const SizedBox(width: 4),
                            Text(
                              '${filteredVehicles.length} araç',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A237E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _VehicleMarker extends StatelessWidget {
  final Vehicle vehicle;

  const _VehicleMarker({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: vehicle.statusColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: vehicle.statusColor.withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.directions_car, color: Colors.white, size: 16),
        ),
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
              ),
            ],
          ),
          child: Text(
            vehicle.plate,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _VehicleInfoCard extends StatelessWidget {
  final Vehicle vehicle;
  final dynamic driver;
  final VoidCallback onClose;

  const _VehicleInfoCard({
    required this.vehicle,
    required this.driver,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: vehicle.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.directions_car,
                        color: vehicle.statusColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicle.plate,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${vehicle.brand} ${vehicle.model}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: onClose,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _InfoItem(
                icon: Icons.speed,
                label: 'Hız',
                value: '${vehicle.speed.toInt()} km/s',
              ),
              _InfoItem(
                icon: Icons.local_gas_station,
                label: 'Yakıt',
                value: '${vehicle.fuelPercentage.toInt()}%',
                valueColor: vehicle.fuelPercentage < 20
                    ? Colors.red
                    : vehicle.fuelPercentage < 40
                        ? Colors.orange
                        : Colors.green,
              ),
              _InfoItem(
                icon: Icons.person,
                label: 'Sürücü',
                value: driver?.name.split(' ')[0] ?? 'Yok',
              ),
              _InfoItem(
                icon: Icons.circle,
                label: 'Durum',
                value: vehicle.statusText,
                valueColor: vehicle.statusColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.15)
      ..strokeWidth = 0.5;

    // Yatay çizgiler
    for (int i = 0; i < 20; i++) {
      final y = size.height / 20 * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Dikey çizgiler
    for (int i = 0; i < 20; i++) {
      final x = size.width / 20 * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // "Yollar" simülasyonu
    final roadPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 3;

    canvas.drawLine(
      Offset(0, size.height * 0.3),
      Offset(size.width, size.height * 0.4),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.4, 0),
      Offset(size.width * 0.5, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.6),
      Offset(size.width * 0.6, size.height * 0.7),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.6, size.height * 0.7),
      Offset(size.width, size.height * 0.5),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
