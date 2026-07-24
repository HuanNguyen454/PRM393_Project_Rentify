import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../rooms/models/room_models.dart';
import '../../rooms/repositories/room_repository.dart';
import '../../rooms/view_models/deleted_rooms_view_model.dart';
import '../../rooms/view_models/rooms_view_model.dart';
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
    final recentlyDeletedRooms =
        ref.watch(recentlyDeletedRoomsProvider)[propertyId] ??
        const <RoomCard>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết khu trọ'),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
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
              const SnackBar(content: Text('Đang tải dữ liệu phòng')),
            );
            return;
          }
          _openRoomForm(context, data);
        },
        icon: const Icon(Icons.add),
        label: const Text('Phòng'),
      ),
      body: AsyncValueView<RoomManagementResponse>(
        value: rooms,
        data: (data) => RefreshIndicator(
          onRefresh: () =>
              ref.refresh(propertyRoomsProvider(propertyId).future),
          child: _buildContent(data, recentlyDeletedRooms),
        ),
      ),
    );
  }

  Widget _buildContent(
    RoomManagementResponse data,
    List<RoomCard> recentlyDeletedRooms,
  ) {
    final floors = _filteredFloors(
      _floorsWithDeleted(data.floors, recentlyDeletedRooms),
    );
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
            labelText: 'Tìm phòng hoặc khách thuê',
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
                label: Text('Tất cả'),
              ),
              ButtonSegment(
                value: PropertyRoomFilter.available,
                icon: Icon(Icons.meeting_room_outlined),
                label: Text('Trống'),
              ),
              ButtonSegment(
                value: PropertyRoomFilter.occupied,
                icon: Icon(Icons.people_outline),
                label: Text('Đang thuê'),
              ),
              ButtonSegment(
                value: PropertyRoomFilter.maintenance,
                icon: Icon(Icons.build_outlined),
                label: Text('Bảo trì'),
              ),
              ButtonSegment(
                value: PropertyRoomFilter.deleted,
                icon: Icon(Icons.delete_outline),
                label: Text('Đã xóa'),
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
          title: 'Sơ đồ phòng',
          subtitle: '$visibleCount phòng hiển thị',
        ),
        const SizedBox(height: 10),
        if (data.floors.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(child: Text('Chưa cấu hình phòng.')),
          )
        else if (floors.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(child: Text('Không có phòng phù hợp.')),
          )
        else
          for (final floor in floors)
            _FloorSection(
              propertyId: widget.propertyId,
              floor: floor,
              onRestore: _restoreRoom,
            ),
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
          PropertyRoomFilter.deleted => status == 'deleted',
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

  List<RoomFloor> _floorsWithDeleted(
    List<RoomFloor> floors,
    List<RoomCard> recentlyDeletedRooms,
  ) {
    if (recentlyDeletedRooms.isEmpty) return floors;

    final deletedById = {
      for (final room in recentlyDeletedRooms) room.roomId: room,
    };
    final merged = <RoomFloor>[];

    for (final floor in floors) {
      final rooms = <RoomCard>[];
      for (final room in floor.rooms) {
        final deletedRoom = deletedById.remove(room.roomId);
        rooms.add(deletedRoom ?? room);
      }
      merged.add(RoomFloor(floorNumber: floor.floorNumber, rooms: rooms));
    }

    if (deletedById.isNotEmpty) {
      final fallbackFloor = floors.isEmpty
          ? 1
          : floors
                .map((floor) => floor.floorNumber)
                .reduce((a, b) => a > b ? a : b);
      merged.add(
        RoomFloor(
          floorNumber: fallbackFloor,
          rooms: deletedById.values.toList()
            ..sort((a, b) => a.roomName.compareTo(b.roomName)),
        ),
      );
    }

    return merged;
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

  Future<void> _restoreRoom(RoomCard room) async {
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .restoreRoom(widget.propertyId, room.roomId),
    );
    forgetDeletedRoom(ref, widget.propertyId, room.roomId);
    ref.invalidate(propertyRoomsProvider(widget.propertyId));
    ref.invalidate(roomsProvider(widget.propertyId));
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
          label: const Text('Khách thuê'),
        ),
        OutlinedButton.icon(
          onPressed: () =>
              context.go('/app/properties/$propertyId/rooms/configure'),
          icon: const Icon(Icons.tune_outlined),
          label: const Text('Cấu hình phòng'),
        ),
        OutlinedButton.icon(
          onPressed: () => context.go('/app/properties/$propertyId/settings'),
          icon: const Icon(Icons.settings_outlined),
          label: const Text('Cài đặt'),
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
          label: 'Tổng phòng',
          value: '${stats.totalRooms}',
          icon: Icons.meeting_room_outlined,
        ),
        MetricTile(
          label: 'Đang thuê',
          value: '${stats.rentedRooms}',
          icon: Icons.people_outline,
          color: const Color(0xFF10B981),
        ),
        MetricTile(
          label: 'Còn trống',
          value: '${stats.emptyRooms}',
          icon: Icons.door_front_door_outlined,
          color: const Color(0xFF0EA5E9),
        ),
        MetricTile(
          label: 'Bảo trì',
          value: '${stats.maintenanceRooms}',
          icon: Icons.build_outlined,
          color: const Color(0xFFF59E0B),
        ),
      ],
    );
  }
}

class _FloorSection extends StatelessWidget {
  const _FloorSection({
    required this.propertyId,
    required this.floor,
    required this.onRestore,
  });

  final int propertyId;
  final RoomFloor floor;
  final ValueChanged<RoomCard> onRestore;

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
              title: 'Tầng ${floor.floorNumber}',
              subtitle: '${floor.rooms.length} phòng',
            ),
            const SizedBox(height: 10),
            for (final room in floor.rooms) ...[
              _RoomCard(
                room: room,
                onTap: room.isDeleted
                    ? null
                    : () => context.go(
                        '/app/properties/$propertyId/rooms/${room.roomId}',
                      ),
                onRestore: room.isDeleted ? () => onRestore(room) : null,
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
  const _RoomCard({required this.room, required this.onTap, this.onRestore});

  final RoomCard room;
  final VoidCallback? onTap;
  final VoidCallback? onRestore;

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
              room.tenantName ?? 'Chưa có khách thuê',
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
                if (onRestore == null)
                  const Icon(Icons.chevron_right)
                else
                  OutlinedButton.icon(
                    onPressed: onRestore,
                    icon: const Icon(Icons.restore_outlined),
                    label: const Text('Khôi phục'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum PropertyRoomFilter { all, available, occupied, maintenance, deleted }
