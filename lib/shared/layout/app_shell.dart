import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  static const destinations = [
    AppDestination('Dashboard', Icons.dashboard_outlined, '/app/dashboard'),
    AppDestination('Khu tro', Icons.apartment_outlined, '/app/properties'),
    AppDestination('Phong', Icons.meeting_room_outlined, '/app/rooms'),
    AppDestination('Khach thue', Icons.people_outline, '/app/tenants'),
    AppDestination('Hop dong', Icons.description_outlined, '/app/contracts'),
    AppDestination('Hoa don', Icons.receipt_long_outlined, '/app/invoices'),
    AppDestination('Thanh toan', Icons.payments_outlined, '/app/payments'),
    AppDestination(
      'Thong bao',
      Icons.notifications_outlined,
      '/app/notifications',
    ),
    AppDestination('Ho so', Icons.person_outline, '/app/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _selectedIndex(location);
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (index) {
                context.go(destinations[index].path);
              },
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    label: Text(destination.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          context.go(destinations[index].path);
        },
        destinations: [
          for (final destination in destinations.take(5))
            NavigationDestination(
              icon: Icon(destination.icon),
              label: destination.label,
            ),
        ],
      ),
    );
  }

  int _selectedIndex(String location) {
    final index = destinations.indexWhere(
      (destination) => location.startsWith(destination.path),
    );
    if (index < 0) return 0;
    return index > 4 ? 4 : index;
  }
}

class AppDestination {
  const AppDestination(this.label, this.icon, this.path);

  final String label;
  final IconData icon;
  final String path;
}
