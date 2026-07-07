import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../rooms/models/room_models.dart';
import '../../rooms/repositories/room_repository.dart';
import '../../rooms/widgets/room_form_dialog.dart';
import '../view_models/properties_view_model.dart';

class PropertyDetailScreen extends ConsumerStatefulWidget {
  const PropertyDetailScreen({super.key, required this.propertyId});

  final int propertyId;

  @override
  ConsumerState<PropertyDetailScreen> createState() =>
      _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends ConsumerState<PropertyDetailScreen> {
  final _searchController = TextEditingController();
  PropertyRoomFilter _filter = PropertyRoomFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final propertyId = widget.propertyId;
    final rooms = ref.watch(propertyRoomsProvider(propertyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiet khu tro'),
        actions: [
          IconButton(
            tooltip: 'Cai dat',
            onPressed: () => context.go('/app/properties/$propertyId/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final data = rooms.asData?.value;
          if (data == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Dang tai du lieu phong')),
            );
            return;
          }
          _openRoomForm(context, data);
        },
        icon: const Icon(Icons.add),
        label: const Text('Phong'),
      ),
      body: AsyncValueView<RoomManagementResponse>(
        value: rooms,
        data: (data) => RefreshIndicator(
          onRefresh: () =>
              ref.refresh(propertyRoomsProvider(propertyId).future),
          child: _buildContent(data),
        ),
      ),
    );
  }

  Widget _buildContent(RoomManagementResponse data) {
    final floors = _filteredFloors(data.floors);
    final visibleCount = floors.fold<int>(
      0,
      (sum, floor) => sum + floor.rooms.length,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _PropertyHeader(data: data),
        const SizedBox(height: 12),
        _ActionRow(propertyId: widget.propertyId),
        const SizedBox(height: 14),
        _StatsGrid(stats: data.stats),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Tim phong hoac khach thue',
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<PropertyRoomFilter>(
            segments: const [
              ButtonSegment(
                value: PropertyRoomFilter.all,
                icon: Icon(Icons.grid_view_outlined),
                label: Text('Tat ca'),
              ),
              ButtonSegment(
                value: PropertyRoomFilter.available,
                icon: Icon(Icons.meeting_room_outlined),
                label: Text('Trong'),
              ),
              ButtonSegment(
                value: PropertyRoomFilter.occupied,
                icon: Icon(Icons.people_outline),
                label: Text('Dang thue'),
              ),
              ButtonSegment(
                value: PropertyRoomFilter.maintenance,
                icon: Icon(Icons.build_outlined),
                label: Text('Bao tri'),
              ),
            ],
            selected: {_filter},
            onSelectionChanged: (value) {
              setState(() => _filter = value.first);
            },
          ),
        ),
        const SizedBox(height: 18),
        SectionHeader(
          title: 'So do phong',
          subtitle: '$visibleCount phong hien thi',
        ),
        const SizedBox(height: 10),
        if (data.floors.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(child: Text('Chua cau hinh phong.')),
          )
        else if (floors.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(child: Text('Khong co phong phu hop.')),
          )
        else
          for (final floor in floors)
            _FloorSection(propertyId: widget.propertyId, floor: floor),
      ],
    );
  }

  List<RoomFloor> _filteredFloors(List<RoomFloor> floors) {
    final query = _query.trim().toLowerCase();
    final filtered = <RoomFloor>[];

    for (final floor in floors) {
      final rooms = floor.rooms.where((room) {
        final status = room.status.toLowerCase();
        final matchesFilter = switch (_filter) {
          PropertyRoomFilter.all => true,
          PropertyRoomFilter.available =>
            status == 'available' || status == 'empty',
          PropertyRoomFilter.occupied => status == 'occupied',
          PropertyRoomFilter.maintenance => status == 'maintenance',
        };
        final matchesQuery =
            query.isEmpty ||
            room.roomName.toLowerCase().contains(query) ||
            (room.tenantName?.toLowerCase().contains(query) ?? false);
        return matchesFilter && matchesQuery;
      }).toList();

      if (rooms.isNotEmpty) {
        filtered.add(RoomFloor(floorNumber: floor.floorNumber, rooms: rooms));
      }
    }

    return filtered;
  }

  Future<void> _openRoomForm(
    BuildContext context,
    RoomManagementResponse data,
  ) async {
    final request = await showDialog<RoomRequest>(
      context: context,
      builder: (_) => RoomFormDialog(data: data),
    );
    if (request == null || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .createRoomMultipart(widget.propertyId, request),
    );
    ref.invalidate(propertyRoomsProvider(widget.propertyId));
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
      ).showSnackBar(const SnackBar(content: Text('Thao tac thanh cong')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}

class _PropertyHeader extends StatelessWidget {
  const _PropertyHeader({required this.data});

  final RoomManagementResponse data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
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
                    data.property.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(data.property.address),
                  if (data.property.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      data.property.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            StatusBadge(label: data.property.status),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.propertyId});

  final int propertyId;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () => context.go('/app/properties/$propertyId/tenants'),
          icon: const Icon(Icons.people_outline),
          label: const Text('Khach thue'),
        ),
        OutlinedButton.icon(
          onPressed: () =>
              context.go('/app/properties/$propertyId/rooms/configure'),
          icon: const Icon(Icons.tune_outlined),
          label: const Text('Cau hinh phong'),
        ),
        OutlinedButton.icon(
          onPressed: () => context.go('/app/properties/$propertyId/settings'),
          icon: const Icon(Icons.settings_outlined),
          label: const Text('Cai dat'),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final RoomStats stats;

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
          label: 'Tong phong',
          value: '${stats.totalRooms}',
          icon: Icons.meeting_room_outlined,
        ),
        MetricTile(
          label: 'Dang thue',
          value: '${stats.rentedRooms}',
          icon: Icons.people_outline,
          color: const Color(0xFF10B981),
        ),
        MetricTile(
          label: 'Con trong',
          value: '${stats.emptyRooms}',
          icon: Icons.door_front_door_outlined,
          color: const Color(0xFF0EA5E9),
        ),
        MetricTile(
          label: 'Bao tri',
          value: '${stats.maintenanceRooms}',
          icon: Icons.build_outlined,
          color: const Color(0xFFF59E0B),
        ),
      ],
    );
  }
}

class _FloorSection extends StatelessWidget {
  const _FloorSection({required this.propertyId, required this.floor});

  final int propertyId;
  final RoomFloor floor;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Tang ${floor.floorNumber}',
              subtitle: '${floor.rooms.length} phong',
            ),
            const SizedBox(height: 10),
            for (final room in floor.rooms) ...[
              _RoomCard(
                room: room,
                onTap: () => context.go(
                  '/app/properties/$propertyId/rooms/${room.roomId}',
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room, required this.onTap});

  final RoomCard room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final occupancy = room.maxOccupants == 0
        ? 0.0
        : room.currentOccupants / room.maxOccupants;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    room.roomName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusBadge(label: room.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              room.tenantName ?? 'Chua co khach thue',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: occupancy.clamp(0.0, 1.0),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${room.currentOccupants}/${room.maxOccupants}'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.payments_outlined, size: 16),
                const SizedBox(width: 4),
                Text('${room.rentPrice.toStringAsFixed(0)} VND'),
                const Spacer(),
                const Icon(Icons.chevron_right),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum PropertyRoomFilter { all, available, occupied, maintenance }
