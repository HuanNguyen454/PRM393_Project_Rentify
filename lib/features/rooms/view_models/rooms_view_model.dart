import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/room_repository.dart';

final roomsProvider = FutureProvider.family<Map<String, dynamic>, int>((
  ref,
  propertyId,
) {
  return ref.watch(roomRepositoryProvider).getRooms(propertyId);
});

final roomDetailProvider =
    FutureProvider.family<Map<String, dynamic>, ({int propertyId, int roomId})>(
      (ref, args) {
        return ref
            .watch(roomRepositoryProvider)
            .getRoomDetail(args.propertyId, args.roomId);
      },
    );
