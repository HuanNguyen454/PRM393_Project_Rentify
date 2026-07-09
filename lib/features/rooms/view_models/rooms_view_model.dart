import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/room_models.dart';
import '../repositories/room_repository.dart';

final roomsProvider = FutureProvider.family<RoomManagementResponse, int>((
  ref,
  propertyId,
) {
  return ref.watch(roomRepositoryProvider).getRooms(propertyId);
});

final roomDetailProvider =
    FutureProvider.family<RoomDetail, ({int propertyId, int roomId})>((
      ref,
      args,
    ) {
      return ref
          .watch(roomRepositoryProvider)
          .getRoomDetail(args.propertyId, args.roomId);
    });

final roomFurnituresProvider =
    FutureProvider.family<List<RoomFurniture>, ({int propertyId, int roomId})>((
      ref,
      args,
    ) {
      return ref
          .watch(roomRepositoryProvider)
          .getRoomFurnitures(args.propertyId, args.roomId);
    });

final furnitureStatusesProvider = FutureProvider<List<FurnitureStatusOption>>((
  ref,
) {
  return ref.watch(roomRepositoryProvider).getFurnitureStatuses();
});

final furnitureCatalogsProvider = FutureProvider<List<FurnitureCatalogOption>>((
  ref,
) {
  return ref.watch(roomRepositoryProvider).getFurnitureCatalogs();
});
