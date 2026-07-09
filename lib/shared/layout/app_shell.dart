import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';

class AppShell extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = _selectedIndex(location);
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final title = _titleForLocation(location);

    if (isWide) {
      return Scaffold(
        appBar: _AppShellBar(title: title),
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
      appBar: _AppShellBar(title: title),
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

  String _titleForLocation(String location) {
    final index = destinations.indexWhere(
      (destination) => location.startsWith(destination.path),
    );
    if (index < 0) return 'Rentify';
    return destinations[index].label;
  }
}

class _AppShellBar extends ConsumerWidget implements PreferredSizeWidget {
  const _AppShellBar({required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      titleSpacing: 16,
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () async {
            await ref.read(authProvider.notifier).logout();
            if (context.mounted) context.go('/login');
          },
          icon: const Icon(Icons.logout),
          tooltip: 'Dang xuat',
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

class AppDestination {
  const AppDestination(this.label, this.icon, this.path);

  final String label;
  final IconData icon;
  final String path;
}
