import 'package:flutter_test/flutter_test.dart';
import 'package:prm393_project_rentify/features/tenants/models/tenant_models.dart';

void main() {
  test('TenantDetail parses room contexts from API response', () {
    final detail = TenantDetail.fromJson({
      'tenantId': 12,
      'fullName': 'Nguyễn Văn A',
      'phone': '0909000000',
      'email': 'a@example.com',
      'identityNo': '123456789',
      'dateOfBirth': '1999-01-02',
      'permanentAddress': 'Hồ Chí Minh',
      'createdAt': '2026-07-01T10:00:00',
      'updatedAt': '2026-07-02T10:00:00',
      'roomContexts': [
        {
          'propertyId': 7,
          'propertyName': 'Nhà trọ Huan',
          'roomId': 103,
          'roomName': '103',
          'contractId': 55,
          'contractStartDate': '2026-07-01',
          'contractEndDate': '2027-07-01',
          'isPrimary': true,
          'occupancyStatus': 'Active',
        },
      ],
    });

    expect(detail.tenantId, 12);
    expect(detail.fullName, 'Nguyễn Văn A');
    expect(detail.dateOfBirth, DateTime(1999, 1, 2));
    expect(detail.roomContexts, hasLength(1));
    expect(detail.roomContexts.single.propertyId, 7);
    expect(detail.roomContexts.single.roomId, 103);
    expect(detail.roomContexts.single.contractEndDate, DateTime(2027, 7, 1));
    expect(detail.roomContexts.single.isPrimary, isTrue);
  });

  test('UpdateTenantRequest maps to backend JSON shape', () {
    final request = UpdateTenantRequest(
      fullName: ' Nguyễn Văn A ',
      phone: ' 0909000000 ',
      email: ' a@example.com ',
      identityNo: ' 123456789 ',
      dateOfBirth: DateTime(1999, 1, 2),
      permanentAddress: ' Hồ Chí Minh ',
    );

    expect(request.toJson(), {
      'fullName': 'Nguyễn Văn A',
      'phone': '0909000000',
      'email': 'a@example.com',
      'identityNo': '123456789',
      'dateOfBirth': '1999-01-02',
      'permanentAddress': 'Hồ Chí Minh',
    });
  });
}
