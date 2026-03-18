import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/fleet_provider.dart';
import '../models/route_model.dart';

class RoutesScreen extends StatefulWidget {
  const RoutesScreen({super.key});

  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A237E),
        title: const Text('Rotalar', style: TextStyle(color: Colors.white)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: 'Aktif'),
            Tab(text: 'Planlanan'),
            Tab(text: 'Tamamlanan'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_road, color: Colors.white),
            onPressed: () => _showCreateRouteDialog(context),
          ),
        ],
      ),
      body: Consumer<FleetProvider>(
        builder: (context, provider, _) {
          final activeRoutes = provider.routes
              .where((r) => r.status == RouteStatus.inProgress)
              .toList();
          final plannedRoutes = provider.routes
              .where((r) => r.status == RouteStatus.planned)
              .toList();
          final completedRoutes = provider.routes
              .where((r) => r.status == RouteStatus.completed)
              .toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _RouteList(routes: activeRoutes, provider: provider),
              _RouteList(routes: plannedRoutes, provider: provider),
              _RouteList(routes: completedRoutes, provider: provider),
            ],
          );
        },
      ),
    );
  }

  void _showCreateRouteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yeni Rota Oluştur'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Rota Adı')),
            SizedBox(height: 8),
            TextField(decoration: InputDecoration(labelText: 'Başlangıç Noktası')),
            SizedBox(height: 8),
            TextField(decoration: InputDecoration(labelText: 'Bitiş Noktası')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A237E),
            ),
            child: const Text('Oluştur', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _RouteList extends StatelessWidget {
  final List<RouteModel> routes;
  final FleetProvider provider;

  const _RouteList({required this.routes, required this.provider});

  @override
  Widget build(BuildContext context) {
    if (routes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.route, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Rota bulunamadı',
              style: TextStyle(color: Colors.grey[500], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: routes.length,
      itemBuilder: (context, index) {
        final route = routes[index];
        final vehicle = provider.getVehicleById(route.vehicleId);
        final driver = provider.getDriverById(route.driverId);
        return _RouteCard(
          route: route,
          vehiclePlate: vehicle?.plate,
          driverName: driver?.name,
        );
      },
    );
  }
}

class _RouteCard extends StatelessWidget {
  final RouteModel route;
  final String? vehiclePlate;
  final String? driverName;

  const _RouteCard({
    required this.route,
    this.vehiclePlate,
    this.driverName,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showRouteDetail(context),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Başlık
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      route.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: route.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      route.statusText,
                      style: TextStyle(
                        color: route.statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Araç ve Sürücü
              Row(
                children: [
                  const Icon(Icons.directions_car,
                      size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    vehiclePlate ?? 'Araç yok',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.person, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    driverName ?? 'Sürücü yok',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // İlerleme çubuğu (aktif rotalar için)
              if (route.status == RouteStatus.inProgress) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${route.completedStops}/${route.stops.length} durak',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    Text(
                      '%${route.progressPercentage.toInt()}',
                      style: TextStyle(
                        color: route.statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: route.progressPercentage / 100,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(route.statusColor),
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 12),
              ],

              // Detaylar
              Row(
                children: [
                  _RouteDetail(
                    icon: Icons.straighten,
                    value: '${route.totalDistance.toStringAsFixed(1)} km',
                  ),
                  const SizedBox(width: 16),
                  _RouteDetail(
                    icon: Icons.schedule,
                    value: '${route.estimatedDuration} dk',
                  ),
                  const SizedBox(width: 16),
                  _RouteDetail(
                    icon: Icons.local_gas_station,
                    value: '${route.fuelConsumption.toStringAsFixed(1)} L',
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('dd MMM', 'tr_TR')
                        .format(route.scheduledDate),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRouteDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      route.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: route.statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        route.statusText,
                        style: TextStyle(
                          color: route.statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.all(24),
                  children: [
                    const Text(
                      'Duraklar',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...route.stops.asMap().entries.map((entry) {
                      final stop = entry.value;
                      return _StopItem(stop: stop, isLast: stop == route.stops.last);
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StopItem extends StatelessWidget {
  final RouteStop stop;
  final bool isLast;

  const _StopItem({required this.stop, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: stop.completed
                      ? Colors.green
                      : const Color(0xFF1A237E),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: stop.completed
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text(
                          stop.order.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.grey[300],
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),

          // İçerik
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stop.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    stop.address,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  if (stop.estimatedArrival != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 12, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            'Tahmini: ${DateFormat('HH:mm').format(stop.estimatedArrival!)}',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteDetail extends StatelessWidget {
  final IconData icon;
  final String value;

  const _RouteDetail({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(value, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }
}
