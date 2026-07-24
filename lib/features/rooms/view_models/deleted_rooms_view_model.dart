import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/room_models.dart';

final recentlyDeletedRoomsProvider =
    NotifierProvider<RecentlyDeletedRoomsNotifier, Map<int, List<RoomCard>>>(
      RecentlyDeletedRoomsNotifier.new,
    );

class RecentlyDeletedRoomsNotifier extends Notifier<Map<int, List<RoomCard>>> {
  @override
  Map<int, List<RoomCard>> build() => const {};

  void remember(int propertyId, RoomCard room) {
    final rooms = [room, ...(state[propertyId] ?? const <RoomCard>[])];
    final deduped = <int, RoomCard>{};
    for (final item in rooms) {
      deduped[item.roomId] = item;
    }
    state = {...state, propertyId: deduped.values.toList()};
  }

  void forget(int propertyId, int roomId) {
    final rooms = (state[propertyId] ?? const <RoomCard>[])
        .where((room) => room.roomId != roomId)
        .toList();
    state = {...state, propertyId: rooms};
  }
}

void rememberDeletedRoom(WidgetRef ref, int propertyId, RoomCard room) {
  ref.read(recentlyDeletedRoomsProvider.notifier).remember(propertyId, room);
}

void forgetDeletedRoom(WidgetRef ref, int propertyId, int roomId) {
  ref.read(recentlyDeletedRoomsProvider.notifier).forget(propertyId, roomId);
}
