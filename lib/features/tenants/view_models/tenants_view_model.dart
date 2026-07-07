import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rooms/models/room_models.dart';
import '../repositories/tenant_repository.dart';

final tenantsProvider = FutureProvider<List<RoomTenant>>((ref) {
  return ref.watch(tenantRepositoryProvider).getTenants();
});

final propertyTenantsProvider = FutureProvider.family<List<RoomTenant>, int>((
  ref,
  propertyId,
) {
  return ref.watch(tenantRepositoryProvider).getTenantsByProperty(propertyId);
});
