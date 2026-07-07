import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../view_models/rooms_view_model.dart';

class RoomsScreen extends ConsumerWidget {
  const RoomsScreen({super.key, this.propertyId});

  final int? propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = propertyId;

    if (id == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quan ly phong')),
        body: const AppEmptyState(
          title: 'Chon khu tro truoc',
          message:
              'Vao Quan ly khu tro va chon mot khu tro de xem danh sach phong.',
          icon: Icons.meeting_room_outlined,
        ),
      );
    }

    final rooms = ref.watch(roomsProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('Quan ly phong')),
      body: AsyncValueView<Map<String, dynamic>>(
        value: rooms,
        data: (data) {
          final items = _items(data['rooms']);
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final room = items[index];
              final roomId = room['roomId'];
              return Card(
                child: ListTile(
                  title: Text('${room['roomName'] ?? 'Phong'}'),
                  subtitle: Text('Trang thai: ${room['status'] ?? ''}'),
                  trailing: Text('${room['rentPrice'] ?? 0}'),
                  onTap: roomId == null
                      ? null
                      : () => context.go('/app/properties/$id/rooms/$roomId'),
                ),
              );
            },
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemCount: items.length,
          );
        },
      ),
    );
  }

  List<Map<String, dynamic>> _items(Object? value) {
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .toList();
  }
}
