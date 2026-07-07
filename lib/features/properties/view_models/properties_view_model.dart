import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/property_models.dart';
import '../repositories/property_repository.dart';
import '../../rooms/models/room_models.dart';
import '../../rooms/repositories/room_repository.dart';

final propertiesProvider = FutureProvider<PropertyManagementResponse>((ref) {
  return ref.watch(propertyRepositoryProvider).getProperties();
});

final propertyRoomsProvider =
    FutureProvider.family<RoomManagementResponse, int>((ref, propertyId) {
      return ref.watch(roomRepositoryProvider).getRooms(propertyId);
    });

final propertyFeeSettingsProvider =
    FutureProvider.family<List<PropertyFeeSetting>, int>((ref, propertyId) {
      return ref.watch(propertyRepositoryProvider).getFeeSettings(propertyId);
    });
