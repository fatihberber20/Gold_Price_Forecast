import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fleet_provider.dart';
import '../models/vehicle.dart';
import '../widgets/stat_card.dart';
import '../widgets/vehicle_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Consumer<FleetProvider>(
        builder: (context, provider, _) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                backgroundColor: const Color(0xFF1A237E),
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text(
                    'Filo Takip',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16, bottom: 50, top: 40),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            _getGreeting(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Özet İstatistikler
                      const Text(
                        'Genel Durum',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.6,
                        children: [
                          StatCard(
                            title: 'Aktif Araç',
                            value: provider.activeVehicleCount.toString(),
                            total: provider.vehicles.length,
                            icon: Icons.directions_car,
                            color: Colors.green,
                          ),
                          StatCard(
                            title: 'Sürücü',
                            value: provider.driverCount.toString(),
                            total: provider.driverCount,
                            icon: Icons.person,
                            color: const Color(0xFF1A237E),
                          ),
                          StatCard(
                            title: 'Aktif Rota',
                            value: provider.activeRouteCount.toString(),
                            total: provider.routes.length,
                            icon: Icons.route,
                            color: Colors.orange,
                          ),
                          StatCard(
                            title: 'Bekleyen Bakım',
                            value: provider.pendingMaintenanceCount.toString(),
                            total: provider.maintenanceRecords.length,
                            icon: Icons.build,
                            color: Colors.red,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Maliyet Özeti
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bu Ay Giderler',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _CostItem(
                                    icon: Icons.local_gas_station,
                                    label: 'Yakıt',
                                    amount: provider.totalFuelCost,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: Colors.white24,
                                ),
                                Expanded(
                                  child: _CostItem(
                                    icon: Icons.build,
                                    label: 'Bakım',
                                    amount: provider.totalMaintenanceCost,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: Colors.white24,
                                ),
                                Expanded(
                                  child: _CostItem(
                                    icon: Icons.account_balance_wallet,
                                    label: 'Toplam',
                                    amount: provider.totalFuelCost +
                                        provider.totalMaintenanceCost,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Araç Listesi
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Araçlar',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text('Tümünü Gör'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final vehicle = provider.vehicles[index];
                    final driver = vehicle.driverId.isNotEmpty
                        ? provider.getDriverById(vehicle.driverId)
                        : null;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: VehicleCard(vehicle: vehicle, driver: driver),
                    );
                  },
                  childCount: provider.vehicles.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],
          );
        },
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Günaydın!';
    if (hour < 18) return 'İyi günler!';
    return 'İyi akşamlar!';
  }
}

class _CostItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final double amount;

  const _CostItem({
    required this.icon,
    required this.label,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        Text(
          '₺${amount.toStringAsFixed(0)}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
