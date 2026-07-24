import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/auth/views/register_screen.dart';
import '../../features/auth/views/reset_password_screen.dart';
import '../../features/contracts/views/contract_detail_screen.dart';
import '../../features/contracts/views/contract_history_screen.dart';
import '../../features/contracts/views/contract_renew_screen.dart';
import '../../features/contracts/views/contracts_screen.dart';
import '../../features/dashboard/views/dashboard_screen.dart';
import '../../features/invoices/views/invoice_create_screen.dart';
import '../../features/chat/views/chat_screen.dart';
import '../../features/invoices/views/invoice_detail_screen.dart';
import '../../features/invoices/views/invoice_history_screen.dart';
import '../../features/invoices/views/invoices_screen.dart';
import '../../features/notifications/views/notifications_screen.dart';
import '../../features/payments/views/payments_screen.dart';
import '../../features/profile/views/edit_profile_screen.dart';
import '../../features/profile/views/profile_screen.dart';
import '../../features/properties/views/property_detail_screen.dart';
import '../../features/properties/views/property_form_screen.dart';
import '../../features/properties/views/property_settings_screen.dart';
import '../../features/properties/views/properties_screen.dart';
import '../../features/rooms/views/room_configure_screen.dart';
import '../../features/rooms/views/room_detail_screen.dart';
import '../../features/rooms/views/rooms_screen.dart';
import '../../features/tenants/views/tenant_detail_screen.dart';
import '../../features/tenants/views/tenant_edit_screen.dart';
import '../../features/tenants/views/tenants_screen.dart';
import '../../features/maintenance/views/maintenance_create_screen.dart';
import '../../features/maintenance/views/maintenance_detail_screen.dart';
import '../../features/maintenance/views/maintenance_screen.dart';
import '../../shared/layout/app_shell.dart';


final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(
    authProvider.select(
      (authState) => authState.hasValue ? authState.value : null,
    ),
  );

  return GoRouter(
    initialLocation: '/login',
    // initialLocation: '/app/dashboard', // Dashboard testing shortcut.
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/login'),
      // GoRoute(path: '/', redirect: (_, _) => '/app/dashboard'),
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
            path: '/app/tenants/:tenantId',
            builder: (_, state) => TenantDetailScreen(
              tenantId: int.parse(state.pathParameters['tenantId']!),
            ),
          ),
          GoRoute(
            path: '/app/tenants/:tenantId/edit',
            builder: (_, state) => TenantEditScreen(
              tenantId: int.parse(state.pathParameters['tenantId']!),
            ),
          ),
          GoRoute(
            path: '/app/contracts',
            builder: (_, _) => const ContractsScreen(),
          ),
          GoRoute(
            path: '/app/contracts/history',
            builder: (_, state) => ContractHistoryScreen(
              propertyId: int.tryParse(
                state.uri.queryParameters['propertyId'] ?? '',
              ),
              roomId: int.tryParse(state.uri.queryParameters['roomId'] ?? ''),
              tenantId: int.tryParse(
                state.uri.queryParameters['tenantId'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/app/contracts/:contractId',
            builder: (_, state) => ContractDetailScreen(
              contractId: int.parse(state.pathParameters['contractId']!),
            ),
          ),
          GoRoute(
            path: '/app/contracts/:contractId/renew',
            builder: (_, state) => ContractRenewScreen(
              contractId: int.parse(state.pathParameters['contractId']!),
            ),
          ),
          GoRoute(
            path: '/app/invoices',
            builder: (_, _) => const InvoicesScreen(),
          ),
          GoRoute(
            path: '/app/invoices/history',
            builder: (_, _) => const InvoiceHistoryScreen(),
          ),
          GoRoute(
            path: '/app/invoices/create',
            builder: (_, state) {
              final roomId = int.tryParse(
                state.uri.queryParameters['roomId'] ?? '',
              );
              if (roomId == null) {
                return const Scaffold(
                  body: Center(child: Text('Thiếu roomId để tạo hóa đơn.')),
                );
              }
              return InvoiceCreateScreen(
                roomId: roomId,
                periodMonth: int.tryParse(
                  state.uri.queryParameters['periodMonth'] ?? '',
                ),
              );
            },
          ),
          GoRoute(
            path: '/app/invoices/:invoiceId',
            builder: (_, state) => InvoiceDetailScreen(
              invoiceId: int.parse(state.pathParameters['invoiceId']!),
            ),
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
            path: '/app/chat',
            builder: (_, _) => const ChatScreen(),
          ),
          GoRoute(
            path: '/app/profile',
            builder: (_, _) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/app/profile/edit',
            builder: (_, _) => const EditProfileScreen(),
          ),
          GoRoute(
            path: '/app/maintenance',
            builder: (context, state) {
              return const MaintenanceScreen();
            },
          ),
          GoRoute(
            path: '/app/maintenance/create',
            builder: (context, state) {
              return const MaintenanceCreateScreen();
            },
          ),
          GoRoute(
            path: '/app/maintenance/:requestId',
            builder: (context, state) {
              final requestId = int.tryParse(
                state.pathParameters['requestId'] ?? '',
              );

              if (requestId == null) {
                return const Scaffold(
                  body: Center(
                    child: Text('Mã yêu cầu không hợp lệ.'),
                  ),
                );
              }

              return MaintenanceDetailScreen(
                requestId: requestId,
              );
            },
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final isAuthRoute =
          state.uri.path == '/login' ||
          state.uri.path == '/register' ||
          state.uri.path == '/reset-password';
      final isAppRoute = state.uri.path.startsWith('/app');
      final isLoggedIn = session?.accessToken.isNotEmpty == true;

      if (isLoggedIn && isAuthRoute) {
        return '/app/dashboard';
      }

      if (!isLoggedIn && isAppRoute) {
        return '/login';
      }

      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Không tìm thấy')),
      body: Center(child: Text(state.error.toString())),
    ),
  );
});
