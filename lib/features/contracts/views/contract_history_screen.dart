import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/section_header.dart';
import '../models/contract_models.dart';
import '../view_models/contracts_view_model.dart';
import '../widgets/contract_list_card.dart';

class ContractHistoryScreen extends ConsumerWidget {
  const ContractHistoryScreen({
    super.key,
    this.propertyId,
    this.roomId,
    this.tenantId,
  });

  final int? propertyId;
  final int? roomId;
  final int? tenantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ContractHistoryQuery(
      propertyId: propertyId,
      roomId: roomId,
      tenantId: tenantId,
    );
    final history = ref.watch(contractHistoryProvider(query));

    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử hợp đồng')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(contractHistoryProvider(query).future),
        child: AsyncValueView<List<ContractListItem>>(
          value: history,
          data: (items) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionHeader(
                  title: _title(),
                  subtitle: '${items.length} hợp đồng',
                ),
                const SizedBox(height: 10),
                if (roomId != null || tenantId != null || propertyId != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (propertyId != null)
                          Chip(label: Text('Tòa nhà #$propertyId')),
                        if (roomId != null)
                          Chip(label: Text('Phòng #$roomId')),
                        if (tenantId != null)
                          Chip(label: Text('Khách #$tenantId')),
                      ],
                    ),
                  ),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(child: Text('Chưa có lịch sử hợp đồng.')),
                  )
                else
                  for (final item in items) ...[
                    ContractListCard(
                      item: item,
                      onOpen: () =>
                          context.push('/app/contracts/${item.contractId}'),
                      onRenew: item.isActive
                          ? () => context.push(
                              '/app/contracts/${item.contractId}/renew',
                            )
                          : null,
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }

  String _title() {
    if (roomId != null) return 'Lịch sử hợp đồng theo phòng';
    if (tenantId != null) return 'Lịch sử hợp đồng theo khách thuê';
    if (propertyId != null) return 'Lịch sử hợp đồng theo tòa nhà';
    return 'Tất cả lịch sử hợp đồng';
  }
}
