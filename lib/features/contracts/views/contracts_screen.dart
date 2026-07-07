import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../view_models/contracts_view_model.dart';

class ContractsScreen extends ConsumerWidget {
  const ContractsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contracts = ref.watch(contractsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Quan ly hop dong')),
      body: AsyncValueView<List<Map<String, dynamic>>>(
        value: contracts,
        data: (items) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              child: ListTile(
                title: Text('${item['tenantName'] ?? 'Khach thue'}'),
                subtitle: Text(
                  '${item['propertyName'] ?? ''} - ${item['roomName'] ?? ''}',
                ),
                trailing: Text('${item['status'] ?? ''}'),
              ),
            );
          },
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemCount: items.length,
        ),
      ),
    );
  }
}
