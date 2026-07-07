import 'package:flutter_riverpod/flutter_riverpod.dart';

final tenantRepositoryProvider = Provider<TenantRepository>((ref) {
  return const PendingTenantRepository();
});

abstract class TenantRepository {
  Future<List<Map<String, dynamic>>> getTenants();
}

class PendingTenantRepository implements TenantRepository {
  const PendingTenantRepository();

  @override
  Future<List<Map<String, dynamic>>> getTenants() async {
    return [];
  }
}
