import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';

class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.child,
    required this.location,
  });

  final Widget child;
  final String location;

  static const mainDestinations = [
    AppDestination(
      'Dashboard',
      Icons.dashboard_outlined,
      '/app/dashboard',
    ),
    AppDestination(
      'Khu trọ',
      Icons.apartment_outlined,
      '/app/properties',
    ),
    AppDestination(
      'Hợp đồng',
      Icons.description_outlined,
      '/app/contracts',
    ),
    AppDestination(
      'Hóa đơn',
      Icons.receipt_long_outlined,
      '/app/invoices',
    ),
  ];

  static const moreDestinations = [
    AppDestination(
      'Trợ lý AI',
      Icons.smart_toy_outlined,
      '/app/chat',
    ),
    AppDestination(
      'Sửa chữa',
      Icons.home_repair_service_outlined,
      '/app/maintenance',
    ),
    AppDestination(
      'Thanh toán',
      Icons.payments_outlined,
      '/app/payments',
    ),
    AppDestination(
      'Thông báo',
      Icons.notifications_outlined,
      '/app/notifications',
    ),
    AppDestination(
      'Hồ sơ',
      Icons.person_outline,
      '/app/profile',
    ),
  ];

  static const allDestinations = [
    ...mainDestinations,
    ...moreDestinations,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final title = _titleForLocation(location);

    if (isWide) {
      return _buildWideLayout(
        context: context,
        title: title,
      );
    }

    return _buildMobileLayout(
      context: context,
      title: title,
    );
  }

  Widget _buildWideLayout({
    required BuildContext context,
    required String title,
  }) {
    final selectedIndex = _wideSelectedIndex(location);

    return Scaffold(
      appBar: _AppShellBar(title: title),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            labelType: NavigationRailLabelType.all,
            onDestinationSelected: (index) {
              context.go(allDestinations[index].path);
            },
            destinations: [
              for (final destination in allDestinations)
                NavigationRailDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(
                    destination.selectedIcon ?? destination.icon,
                  ),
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

  Widget _buildMobileLayout({
    required BuildContext context,
    required String title,
  }) {
    final selectedIndex = _mobileSelectedIndex(location);

    return Scaffold(
      appBar: _AppShellBar(title: title),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          if (index < mainDestinations.length) {
            context.go(mainDestinations[index].path);
            return;
          }

          _showMoreMenu(context);
        },
        destinations: [
          for (final destination in mainDestinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(
                destination.selectedIcon ?? destination.icon,
              ),
              label: destination.label,
            ),
          const NavigationDestination(
            icon: Icon(Icons.more_horiz),
            selectedIcon: Icon(Icons.more),
            label: 'Thêm',
          ),
        ],
      ),
    );
  }

  int _wideSelectedIndex(String currentLocation) {
    final index = allDestinations.indexWhere(
          (destination) => currentLocation.startsWith(destination.path),
    );

    return index < 0 ? 0 : index;
  }

  int _mobileSelectedIndex(String currentLocation) {
    final mainIndex = mainDestinations.indexWhere(
          (destination) => currentLocation.startsWith(destination.path),
    );

    if (mainIndex >= 0) {
      return mainIndex;
    }

    final isMoreDestination = moreDestinations.any(
          (destination) => currentLocation.startsWith(destination.path),
    );

    if (isMoreDestination) {
      return 4;
    }

    return 0;
  }

  String _titleForLocation(String currentLocation) {
    final index = allDestinations.indexWhere(
          (destination) => currentLocation.startsWith(destination.path),
    );

    if (index < 0) {
      return 'Rentify';
    }

    return allDestinations[index].label;
  }

  Future<void> _showMoreMenu(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (bottomSheetContext) {
        final theme = Theme.of(bottomSheetContext);

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chức năng khác',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              for (final destination in moreDestinations)
                _MoreMenuItem(
                  destination: destination,
                  isSelected: location.startsWith(destination.path),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    context.go(destination.path);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MoreMenuItem extends StatelessWidget {
  const _MoreMenuItem({
    required this.destination,
    required this.isSelected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          destination.icon,
          color: isSelected ? theme.colorScheme.primary : null,
        ),
        title: Text(
          destination.label,
          style: TextStyle(
            color: isSelected ? theme.colorScheme.primary : null,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        trailing: isSelected
            ? Icon(
          Icons.check,
          color: theme.colorScheme.primary,
        )
            : const Icon(Icons.chevron_right),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: isSelected
            ? theme.colorScheme.primaryContainer.withOpacity(0.45)
            : null,
      ),
    );
  }
}

class _AppShellBar extends ConsumerWidget
    implements PreferredSizeWidget {
  const _AppShellBar({
    required this.title,
  });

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

            if (context.mounted) {
              context.go('/login');
            }
          },
          icon: const Icon(Icons.logout),
          tooltip: 'Đăng xuất',
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

class AppDestination {
  const AppDestination(
      this.label,
      this.icon,
      this.path, {
        this.selectedIcon,
      });

  final String label;
  final IconData icon;
  final String path;
  final IconData? selectedIcon;
}