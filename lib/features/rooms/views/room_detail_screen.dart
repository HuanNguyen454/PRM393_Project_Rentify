import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../view_models/rooms_view_model.dart';

class RoomDetailScreen extends ConsumerWidget {
  const RoomDetailScreen({
    super.key,
    required this.propertyId,
    required this.roomId,
  });

  final int propertyId;
  final int roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = ref.watch(
      roomDetailProvider((propertyId: propertyId, roomId: roomId)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiet phong')),
      body: AsyncValueView<Map<String, dynamic>>(
        value: room,
        data: (data) {
          final tenants = _items(data['tenants']);
          final fees = _items(data['effectiveFees']);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                '${data['roomName'] ?? 'Phong'}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text('Trang thai: ${data['status'] ?? ''}'),
              Text('Gia thue: ${data['rentPrice'] ?? 0}'),
              Text('So nguoi toi da: ${data['maxOccupants'] ?? 0}'),
              const SizedBox(height: 24),
              Text(
                'Khach thue',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final tenant in tenants)
                ListTile(
                  title: Text('${tenant['fullName'] ?? ''}'),
                  subtitle: Text('${tenant['phone'] ?? tenant['email'] ?? ''}'),
                ),
              const SizedBox(height: 16),
              Text(
                'Phi ap dung',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final fee in fees)
                ListTile(
                  title: Text('${fee['feeTypeName'] ?? ''}'),
                  trailing: Text(
                    '${fee['unitPrice'] ?? fee['baseAmount'] ?? 0}',
                  ),
                ),
            ],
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
