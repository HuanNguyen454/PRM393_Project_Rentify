import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../view_models/properties_view_model.dart';

class PropertiesScreen extends ConsumerWidget {
  const PropertiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final properties = ref.watch(propertiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Quan ly khu tro')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(propertiesProvider.future),
        child: AsyncValueView<Map<String, dynamic>>(
          value: properties,
          data: (data) {
            final items = _items(data['properties']);
            if (items.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 160),
                  const Center(child: Text('Chua co khu tro nao tu API.')),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final item = items[index];
                final id = item['propertyId'];
                return Card(
                  child: ListTile(
                    title: Text('${item['name'] ?? 'Khu tro'}'),
                    subtitle: Text('${item['address'] ?? ''}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: id == null
                        ? null
                        : () => context.go('/app/properties/$id/rooms'),
                  ),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemCount: items.length,
            );
          },
        ),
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
