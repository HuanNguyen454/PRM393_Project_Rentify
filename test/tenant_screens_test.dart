import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prm393_project_rentify/features/rooms/models/room_models.dart';
import 'package:prm393_project_rentify/features/tenants/models/tenant_models.dart';
import 'package:prm393_project_rentify/features/tenants/repositories/tenant_repository.dart';
import 'package:prm393_project_rentify/features/tenants/views/tenant_detail_screen.dart';
import 'package:prm393_project_rentify/features/tenants/views/tenant_edit_screen.dart';

void main() {
  testWidgets('Tenant detail screen displays tenant information', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tenantRepositoryProvider.overrideWithValue(_FakeTenantRepository()),
        ],
        child: const MaterialApp(home: TenantDetailScreen(tenantId: 12)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nguyễn Văn A'), findsWidgets);
    expect(find.text('Nhà trọ Huan - Phòng 103'), findsOneWidget);
    expect(find.text('0909000000'), findsOneWidget);
    expect(find.text('123456789'), findsOneWidget);
  });

  testWidgets('Tenant edit screen validates required fields', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tenantRepositoryProvider.overrideWithValue(
            _FakeTenantRepository(emptyDetail: true),
          ),
        ],
        child: const MaterialApp(home: TenantEditScreen(tenantId: 12)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pump();

    expect(find.text('Bắt buộc'), findsNWidgets(5));
  });
}

class _FakeTenantRepository implements TenantRepository {
  const _FakeTenantRepository({this.emptyDetail = false});

  final bool emptyDetail;

  @override
  Future<List<RoomTenant>> getTenants() async => const [];

  @override
  Future<List<RoomTenant>> getTenantsByProperty(int propertyId) async =>
      const [];

  @override
  Future<TenantDetail> getTenantDetail(int tenantId) async {
    if (emptyDetail) {
      return TenantDetail(
        tenantId: tenantId,
        fullName: '',
        phone: null,
        email: null,
        identityNo: null,
        dateOfBirth: null,
        permanentAddress: null,
        createdAt: null,
        updatedAt: null,
        roomContexts: const [],
      );
    }

    return TenantDetail(
      tenantId: tenantId,
      fullName: 'Nguyễn Văn A',
      phone: '0909000000',
      email: 'a@example.com',
      identityNo: '123456789',
      dateOfBirth: DateTime(1999, 1, 2),
      permanentAddress: 'Hồ Chí Minh',
      createdAt: DateTime(2026, 7, 1),
      updatedAt: DateTime(2026, 7, 2),
      roomContexts: [
        TenantRoomContext(
          propertyId: 7,
          propertyName: 'Nhà trọ Huan',
          roomId: 103,
          roomName: '103',
          contractId: 55,
          contractStartDate: DateTime(2026, 7, 1),
          contractEndDate: DateTime(2027, 7, 1),
          isPrimary: true,
          occupancyStatus: 'Active',
        ),
      ],
    );
  }

  @override
  Future<TenantDetail> updateTenant(
    int tenantId,
    UpdateTenantRequest request,
  ) async {
    return getTenantDetail(tenantId);
  }
}
