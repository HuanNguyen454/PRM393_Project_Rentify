import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../properties/view_models/properties_view_model.dart';
import '../models/contract_models.dart';
import '../view_models/contracts_view_model.dart';
import '../widgets/contract_list_card.dart';

class ContractsScreen extends ConsumerStatefulWidget {
  const ContractsScreen({super.key});

  @override
  ConsumerState<ContractsScreen> createState() => _ContractsScreenState();
}

class _ContractsScreenState extends ConsumerState<ContractsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(contractListQueryProvider);
    final contracts = ref.watch(contractsProvider);
    final properties = ref.watch(propertiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý hợp đồng'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/app/contracts/history'),
            icon: const Icon(Icons.history),
            label: const Text('Lịch sử'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(contractsProvider.future),
        child: AsyncValueView<List<ContractListItem>>(
          value: contracts,
          data: (items) {
            final filtered = _filtered(items);
            final activeCount = items.where((item) => item.isActive).length;
            final expiringCount = items
                .where(
                  (item) =>
                      item.isActive &&
                      item.daysRemaining >= 0 &&
                      item.daysRemaining <= 30,
                )
                .length;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.extent(
                  maxCrossAxisExtent: 260,
                  mainAxisExtent: 72,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    MetricTile(
                      label: 'Kết quả',
                      value: '${items.length}',
                      icon: Icons.description_outlined,
                    ),
                    MetricTile(
                      label: 'Đang hiệu lực',
                      value: '$activeCount',
                      icon: Icons.check_circle_outline,
                      color: const Color(0xFF10B981),
                    ),
                    MetricTile(
                      label: 'Sắp hết hạn',
                      value: '$expiringCount',
                      icon: Icons.schedule_outlined,
                      color: const Color(0xFFF59E0B),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Tìm theo phòng, tòa nhà, khách thuê',
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 12),
                properties.when(
                  data: (data) {
                    final options = data.properties;
                    return DropdownButtonFormField<int?>(
                      key: ValueKey(query.propertyId),
                      initialValue: query.propertyId,
                      decoration: const InputDecoration(
                        labelText: 'Tòa nhà',
                        prefixIcon: Icon(Icons.apartment_outlined),
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Tất cả tòa nhà'),
                        ),
                        for (final property in options)
                          DropdownMenuItem<int?>(
                            value: property.propertyId,
                            child: Text(property.name),
                          ),
                      ],
                      onChanged: (value) {
                        ref
                            .read(contractListQueryProvider.notifier)
                            .setPropertyId(value);
                      },
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<ContractStatusFilter>(
                    segments: const [
                      ButtonSegment(
                        value: ContractStatusFilter.active,
                        label: Text('Hiệu lực'),
                      ),
                      ButtonSegment(
                        value: ContractStatusFilter.expiring,
                        label: Text('Sắp hết hạn'),
                      ),
                      ButtonSegment(
                        value: ContractStatusFilter.expired,
                        label: Text('Hết hạn'),
                      ),
                      ButtonSegment(
                        value: ContractStatusFilter.cancelled,
                        label: Text('Đã hủy'),
                      ),
                      ButtonSegment(
                        value: ContractStatusFilter.all,
                        label: Text('Tất cả'),
                      ),
                    ],
                    selected: {query.filter},
                    onSelectionChanged: (value) {
                      ref
                          .read(contractListQueryProvider.notifier)
                          .setFilter(value.first);
                    },
                  ),
                ),
                const SizedBox(height: 18),
                SectionHeader(
                  title: _subtitleFor(query.filter),
                  subtitle: '${filtered.length} hợp đồng',
                ),
                const SizedBox(height: 10),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(
                      child: Text(
                        'Không có hợp đồng nào. Hợp đồng thường được tạo qua luồng Cho thuê phòng.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  for (final item in filtered) ...[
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

  List<ContractListItem> _filtered(List<ContractListItem> items) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items.where((item) {
      return item.tenantName.toLowerCase().contains(query) ||
          item.roomName.toLowerCase().contains(query) ||
          item.propertyName.toLowerCase().contains(query);
    }).toList();
  }

  String _subtitleFor(ContractStatusFilter filter) {
    return switch (filter) {
      ContractStatusFilter.active => 'Hợp đồng đang hiệu lực',
      ContractStatusFilter.expiring => 'Hợp đồng sắp hết hạn (30 ngày)',
      ContractStatusFilter.expired => 'Hợp đồng đã hết hạn',
      ContractStatusFilter.cancelled => 'Hợp đồng đã hủy',
      ContractStatusFilter.all => 'Tất cả hợp đồng',
    };
  }
}
