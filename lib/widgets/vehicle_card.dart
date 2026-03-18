import 'package:flutter/material.dart';
import '../models/vehicle.dart';
import '../models/driver.dart';

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final Driver? driver;

  const VehicleCard({super.key, required this.vehicle, this.driver});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Başlık
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: vehicle.statusColor.withOpacity(0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: vehicle.statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.directions_car,
                    color: vehicle.statusColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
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
                        '${vehicle.brand} ${vehicle.model} ${vehicle.year}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: vehicle.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: vehicle.statusColor.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: vehicle.statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        vehicle.statusText,
                        style: TextStyle(
                          color: vehicle.statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Detaylar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Yakıt ve hız
                Row(
                  children: [
                    Expanded(
                      child: _MetricBar(
                        label: 'Yakıt',
                        value: vehicle.fuelPercentage,
                        valueText: '${vehicle.fuelPercentage.toInt()}%',
                        color: vehicle.fuelPercentage < 20
                            ? Colors.red
                            : vehicle.fuelPercentage < 40
                                ? Colors.orange
                                : Colors.green,
                        icon: Icons.local_gas_station,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _SpeedChip(speed: vehicle.speed),
                  ],
                ),
                const SizedBox(height: 12),

                // Sürücü ve km
                Row(
                  children: [
                    const Icon(Icons.person, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      driver?.name ?? 'Sürücü atanmamış',
                      style: TextStyle(
                        color: driver != null
                            ? Colors.black87
                            : Colors.grey[500],
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.speed, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${vehicle.mileage} km',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricBar extends StatelessWidget {
  final String label;
  final double value;
  final String valueText;
  final Color color;
  final IconData icon;

  const _MetricBar({
    required this.label,
    required this.value,
    required this.valueText,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const Spacer(),
            Text(
              valueText,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}

class _SpeedChip extends StatelessWidget {
  final double speed;

  const _SpeedChip({required this.speed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: speed > 0 ? Colors.blue.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(
            Icons.speed,
            size: 14,
            color: speed > 0 ? Colors.blue : Colors.grey,
          ),
          const SizedBox(width: 4),
          Text(
            '${speed.toInt()} km/s',
            style: TextStyle(
              color: speed > 0 ? Colors.blue : Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
