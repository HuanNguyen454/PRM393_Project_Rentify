import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/views/login_screen.dart';
import '../../features/auth/views/register_screen.dart';
import '../../features/auth/views/reset_password_screen.dart';
import '../../features/contracts/views/contracts_screen.dart';
import '../../features/dashboard/views/dashboard_screen.dart';
import '../../features/invoices/views/invoices_screen.dart';
import '../../features/notifications/views/notifications_screen.dart';
import '../../features/payments/views/payments_screen.dart';
import '../../features/profile/views/profile_screen.dart';
import '../../features/properties/views/property_detail_screen.dart';
import '../../features/properties/views/property_form_screen.dart';
import '../../features/properties/views/property_settings_screen.dart';
import '../../features/properties/views/properties_screen.dart';
import '../../features/rooms/views/room_configure_screen.dart';
import '../../features/rooms/views/room_detail_screen.dart';
import '../../features/rooms/views/rooms_screen.dart';
import '../../features/tenants/views/tenants_screen.dart';
import '../../shared/layout/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/login'),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: '/reset-password',
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(location: state.uri.path, child: child);
        },
        routes: [
          GoRoute(
            path: '/app/dashboard',
            builder: (_, _) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/app/properties',
            builder: (_, _) => const PropertiesScreen(),
          ),
          GoRoute(
            path: '/app/properties/new',
            builder: (_, _) => const PropertyFormScreen(),
          ),
          GoRoute(
            path: '/app/properties/:propertyId',
            builder: (_, state) => PropertyDetailScreen(
              propertyId: int.parse(state.pathParameters['propertyId']!),
            ),
          ),
          GoRoute(
            path: '/app/properties/:propertyId/settings',
            builder: (_, state) => PropertySettingsScreen(
              propertyId: int.parse(state.pathParameters['propertyId']!),
            ),
          ),
          GoRoute(
            path: '/app/properties/:propertyId/tenants',
            builder: (_, state) => TenantsScreen(
              propertyId: int.parse(state.pathParameters['propertyId']!),
            ),
          ),
          GoRoute(path: '/app/rooms', builder: (_, _) => const RoomsScreen()),
          GoRoute(
            path: '/app/properties/:propertyId/rooms',
            builder: (_, state) => RoomsScreen(
              propertyId: int.tryParse(
                state.pathParameters['propertyId'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/app/properties/:propertyId/rooms/configure',
            builder: (_, state) => RoomConfigureScreen(
              propertyId: int.parse(state.pathParameters['propertyId']!),
              propertyName: state.extra as String?,
            ),
          ),
          GoRoute(
            path: '/app/properties/:propertyId/rooms/:roomId',
            builder: (_, state) => RoomDetailScreen(
              propertyId: int.parse(state.pathParameters['propertyId']!),
              roomId: int.parse(state.pathParameters['roomId']!),
            ),
          ),
          GoRoute(
            path: '/app/tenants',
            builder: (_, _) => const TenantsScreen(),
          ),
          GoRoute(
            path: '/app/contracts',
            builder: (_, _) => const ContractsScreen(),
          ),
          GoRoute(
            path: '/app/invoices',
            builder: (_, _) => const InvoicesScreen(),
          ),
          GoRoute(
            path: '/app/payments',
            builder: (_, _) => const PaymentsScreen(),
          ),
          GoRoute(
            path: '/app/notifications',
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/app/profile',
            builder: (_, _) => const ProfileScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Khong tim thay')),
      body: Center(child: Text(state.error.toString())),
    ),
  );
});
