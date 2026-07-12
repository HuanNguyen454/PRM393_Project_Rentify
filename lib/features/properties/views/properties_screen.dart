import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/property_models.dart';
import '../repositories/property_repository.dart';
import '../view_models/properties_view_model.dart';

class PropertiesScreen extends ConsumerStatefulWidget {
  const PropertiesScreen({super.key});

  @override
  ConsumerState<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends ConsumerState<PropertiesScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final properties = ref.watch(propertiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý khu trọ'),
        actions: [
          IconButton(
            tooltip: 'Khôi phục bằng ID',
            onPressed: () => _restoreById(context),
            icon: const Icon(Icons.restore_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/app/properties/new'),
        icon: const Icon(Icons.add),
        label: const Text('Khu trọ'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(propertiesProvider.future),
        child: AsyncValueView<PropertyManagementResponse>(
          value: properties,
          data: (data) {
            final items = _filtered(data.properties);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryGrid(summary: data.summary),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Tìm khu trọ theo tên hoặc địa chỉ',
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Danh sách khu trọ',
                  subtitle: '${items.length} kết quả',
                ),
                const SizedBox(height: 10),
                if (items.isEmpty)
                  const _EmptyPropertyList()
                else
                  for (final item in items) ...[
                    _PropertyCard(
                      property: item,
                      onOpen: () =>
                          context.go('/app/properties/${item.propertyId}'),
                      onEdit: () => context.go(
                        '/app/properties/${item.propertyId}/settings',
                      ),
                      onDelete: () => _deleteProperty(context, item),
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

  List<PropertyCard> _filtered(List<PropertyCard> properties) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return properties;
    return properties.where((property) {
      return property.name.toLowerCase().contains(query) ||
          property.address.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _deleteProperty(
    BuildContext context,
    PropertyCard property,
  ) async {
    final confirmed = await _confirm(
      context,
      title: 'Xóa khu trọ?',
      message: 'Khu trọ sẽ bị xóa mềm và có thể khôi phục bằng ID.',
    );
    if (!confirmed || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(propertyRepositoryProvider)
          .deleteProperty(property.propertyId),
    );
    ref.invalidate(propertiesProvider);
  }

  Future<void> _restoreById(BuildContext context) async {
    final id = await showDialog<int>(
      context: context,
      builder: (_) => const _RestorePropertyDialog(),
    );
    if (id == null || !context.mounted) return;
    await _runAction(
      context,
      () => ref.read(propertyRepositoryProvider).restoreProperty(id),
    );
    ref.invalidate(propertiesProvider);
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Đồng ý'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _runAction(
    BuildContext context,
    Future<Object?> Function() action,
  ) async {
    try {
      await action();
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Thao tác thành công')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final PropertySummary summary;

  @override
  Widget build(BuildContext context) {
    return GridView.extent(
      maxCrossAxisExtent: 260,
      mainAxisExtent: 72,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        MetricTile(
          label: 'Khu trọ',
          value: '${summary.totalProperties}',
          icon: Icons.apartment_outlined,
        ),
        MetricTile(
          label: 'Tổng phòng',
          value: '${summary.totalRooms}',
          icon: Icons.meeting_room_outlined,
          color: const Color(0xFF994200),
        ),
        MetricTile(
          label: 'Đang thuê',
          value: '${summary.occupiedRooms}',
          icon: Icons.people_outline,
          color: const Color(0xFF10B981),
        ),
        MetricTile(
          label: 'Lấp đầy',
          value: '${summary.occupancyRate.toStringAsFixed(0)}%',
          icon: Icons.trending_up,
          color: const Color(0xFFF59E0B),
        ),
      ],
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({
    required this.property,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final PropertyCard property;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final occupancy = (property.occupancyRate / 100).clamp(0.0, 1.0);

    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.apartment_outlined,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          property.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          property.address,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<_PropertyAction>(
                    onSelected: (action) {
                      switch (action) {
                        case _PropertyAction.open:
                          onOpen();
                          return;
                        case _PropertyAction.edit:
                          onEdit();
                          return;
                        case _PropertyAction.delete:
                          onDelete();
                          return;
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: _PropertyAction.open,
                        child: Text('Xem phòng'),
                      ),
                      PopupMenuItem(
                        value: _PropertyAction.edit,
                        child: Text('Sửa'),
                      ),
                      PopupMenuItem(
                        value: _PropertyAction.delete,
                        child: Text('Xóa'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  StatusBadge(label: property.status),
                  const SizedBox(width: 8),
                  Text('${property.totalRooms} phòng'),
                  const Spacer(),
                  Text('${property.occupancyRate.toStringAsFixed(0)}%'),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: occupancy),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPropertyList extends StatelessWidget {
  const _EmptyPropertyList();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),
      child: Center(child: Text('Chưa có khu trọ phù hợp.')),
    );
  }
}

class _RestorePropertyDialog extends StatefulWidget {
  const _RestorePropertyDialog();

  @override
  State<_RestorePropertyDialog> createState() => _RestorePropertyDialogState();
}

class _RestorePropertyDialogState extends State<_RestorePropertyDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Khôi phục khu trọ'),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'Property ID'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, int.tryParse(_controller.text.trim())),
          child: const Text('Khôi phục'),
        ),
      ],
    );
  }
}

enum _PropertyAction { open, edit, delete }
