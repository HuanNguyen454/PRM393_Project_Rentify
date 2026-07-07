import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_selector/file_selector.dart';

import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/room_models.dart';
import '../repositories/room_repository.dart';
import '../view_models/rooms_view_model.dart';

class RoomsScreen extends ConsumerStatefulWidget {
  const RoomsScreen({super.key, this.propertyId});

  final int? propertyId;

  @override
  ConsumerState<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends ConsumerState<RoomsScreen> {
  final _searchController = TextEditingController();
  RoomFilter _filter = RoomFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.propertyId;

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
      appBar: AppBar(
        title: const Text('Quan ly phong'),
        actions: [
          IconButton(
            tooltip: 'Cau hinh phong',
            onPressed: () => context.go('/app/properties/$id/rooms/configure'),
            icon: const Icon(Icons.tune_outlined),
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
          _openRoomForm(context, id, data);
        },
        icon: const Icon(Icons.add),
        label: const Text('Phong'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(roomsProvider(id).future),
        child: AsyncValueView<RoomManagementResponse>(
          value: rooms,
          data: (data) {
            final floors = _filteredFloors(data.floors);
            final visibleCount = floors.fold<int>(
              0,
              (sum, floor) => sum + floor.rooms.length,
            );

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _PropertyHeader(data: data),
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
                  child: SegmentedButton<RoomFilter>(
                    segments: const [
                      ButtonSegment(
                        value: RoomFilter.all,
                        icon: Icon(Icons.grid_view_outlined),
                        label: Text('Tat ca'),
                      ),
                      ButtonSegment(
                        value: RoomFilter.available,
                        icon: Icon(Icons.meeting_room_outlined),
                        label: Text('Trong'),
                      ),
                      ButtonSegment(
                        value: RoomFilter.occupied,
                        icon: Icon(Icons.people_outline),
                        label: Text('Dang thue'),
                      ),
                      ButtonSegment(
                        value: RoomFilter.maintenance,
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
                const SizedBox(height: 8),
                if (floors.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(child: Text('Khong co phong phu hop.')),
                  )
                else
                  for (final floor in floors)
                    _FloorSection(
                      floor: floor,
                      onRoomTap: (room) => context.go(
                        '/app/properties/$id/rooms/${room.roomId}',
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<RoomFloor> _filteredFloors(List<RoomFloor> floors) {
    final query = _query.trim().toLowerCase();
    final filtered = <RoomFloor>[];

    for (final floor in floors) {
      final rooms = floor.rooms.where((room) {
        final status = room.status.toLowerCase();
        final matchesFilter = switch (_filter) {
          RoomFilter.all => true,
          RoomFilter.available => status == 'available' || status == 'empty',
          RoomFilter.occupied => status == 'occupied',
          RoomFilter.maintenance => status == 'maintenance',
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
    int propertyId,
    RoomManagementResponse data,
  ) async {
    final request = await showDialog<RoomRequest>(
      context: context,
      builder: (_) => _RoomFormDialog(data: data),
    );
    if (request == null || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .createRoomMultipart(propertyId, request),
    );
    ref.invalidate(roomsProvider(propertyId));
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
          children: [
            Container(
              width: 46,
              height: 46,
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
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    data.property.address,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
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
  const _FloorSection({required this.floor, required this.onRoomTap});

  final RoomFloor floor;
  final void Function(RoomCard room) onRoomTap;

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
              _RoomCard(room: room, onTap: () => onRoomTap(room)),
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

class _RoomFormDialog extends StatefulWidget {
  const _RoomFormDialog({required this.data});

  final RoomManagementResponse data;

  @override
  State<_RoomFormDialog> createState() => _RoomFormDialogState();
}

class _RoomFormDialogState extends State<_RoomFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rentController = TextEditingController();
  final _maxController = TextEditingController();
  final _imagePaths = <String>[];
  late final List<int> _floors;
  late final Map<int, String> _suggestedNamesByFloor;
  late int _selectedFloor;
  late int _previousFloor;
  late String _previousSuggestion;

  @override
  void initState() {
    super.initState();
    _floors = _buildAvailableFloors(widget.data);
    _selectedFloor = _resolveInitialFloor(widget.data, _floors);
    _previousFloor = _selectedFloor;
    _suggestedNamesByFloor = {
      for (final floor in _floors) floor: _suggestRoomName(widget.data, floor),
    };
    _previousSuggestion = _suggestedNamesByFloor[_selectedFloor] ?? '';
    _nameController.text = _previousSuggestion;
    _rentController.text = _formatNumber(_defaultRentForFloor(_selectedFloor));
    _maxController.text = '2';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rentController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final dialogWidth = size.width * 0.8;
    final suggestion = _suggestedNamesByFloor[_selectedFloor] ?? '';

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: dialogWidth,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: size.height * 0.86),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tao phong',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Chon tang hien co, dat ten phong va tai anh phong neu co.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _FloorChip(floor: _selectedFloor),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _FieldGrid(
                            children: [
                              DropdownButtonFormField<int>(
                                initialValue: _selectedFloor,
                                decoration: const InputDecoration(
                                  labelText: 'Tang',
                                  prefixIcon: Icon(Icons.layers_outlined),
                                ),
                                items: _floors
                                    .map(
                                      (floor) => DropdownMenuItem(
                                        value: floor,
                                        child: Text('Tang $floor'),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  _changeFloor(value);
                                },
                              ),
                              TextFormField(
                                controller: _nameController,
                                decoration: InputDecoration(
                                  labelText: 'Ten phong moi',
                                  hintText: suggestion.isEmpty
                                      ? 'Vi du: 101 hoac VIP 1'
                                      : 'Vi du: $suggestion hoac VIP 1',
                                  prefixIcon: const Icon(
                                    Icons.door_front_door_outlined,
                                  ),
                                ),
                                validator: _roomName,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _FieldGrid(
                            children: [
                              TextFormField(
                                controller: _rentController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Gia thue (VND/thang)',
                                  prefixIcon: Icon(Icons.payments_outlined),
                                  suffixText: 'VND',
                                ),
                                validator: _rentPrice,
                              ),
                              TextFormField(
                                controller: _maxController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'So nguoi o toi da',
                                  prefixIcon: Icon(Icons.people_outline),
                                ),
                                validator: _maxOccupants,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4ED),
                              border: Border.all(
                                color: const Color(0xFFFED7AA),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.auto_awesome_outlined,
                                  color: theme.colorScheme.primary,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Ten goi y cho tang $_selectedFloor: ${suggestion.isEmpty ? '101' : suggestion}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: const Color(0xFF994200),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: _pickImages,
                              icon: const Icon(Icons.image_outlined),
                              label: Text(
                                _imagePaths.isEmpty
                                    ? 'Chon anh phong'
                                    : '${_imagePaths.length} anh da chon',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Huy'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Xac nhan them'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _changeFloor(int newFloor) {
    final newSuggestion = _suggestedNamesByFloor[newFloor] ?? '';
    final currentName = _nameController.text.trim();
    final shouldAutoUpdate =
        currentName.isEmpty ||
        currentName == _previousSuggestion ||
        (RegExp(r'^\d+$').hasMatch(currentName) &&
            currentName.startsWith('$_previousFloor'));

    setState(() {
      if (shouldAutoUpdate) {
        _nameController.text = _buildNameForFloor(
          currentName,
          _previousFloor,
          newFloor,
          newSuggestion,
        );
      }
      _previousFloor = newFloor;
      _previousSuggestion = newSuggestion;
      _selectedFloor = newFloor;
    });
  }

  String _buildNameForFloor(
    String currentName,
    int oldFloor,
    int newFloor,
    String fallbackSuggestion,
  ) {
    final trimmed = currentName.trim();
    final oldPrefix = '$oldFloor';
    final newPrefix = '$newFloor';

    if (RegExp(r'^\d+$').hasMatch(trimmed) &&
        trimmed.startsWith(oldPrefix) &&
        trimmed.length > oldPrefix.length) {
      return fallbackSuggestion.isEmpty
          ? '$newPrefix${trimmed.substring(oldPrefix.length)}'
          : fallbackSuggestion;
    }

    return fallbackSuggestion.isEmpty ? trimmed : fallbackSuggestion;
  }

  String? _roomName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Ten phong moi la bat buoc';
    if (trimmed.length > 50) return 'Ten phong toi da 50 ky tu';
    return null;
  }

  String? _rentPrice(String? value) {
    final parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null) return 'Nhap gia thue hop le';
    if (parsed < 100000 || parsed > 999999999) {
      return 'Gia thue phai trong khoang 100000 den 999999999';
    }
    return null;
  }

  String? _maxOccupants(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null) return 'Nhap so nguoi hop le';
    if (parsed < 1 || parsed > 20) {
      return 'So nguoi o toi da phai trong khoang 1 den 20';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      RoomRequest(
        roomName: _nameController.text.trim(),
        rentPrice: double.parse(_rentController.text.trim()),
        maxOccupants: int.parse(_maxController.text.trim()),
        floor: _selectedFloor,
        imagePaths: _imagePaths,
      ),
    );
  }

  Future<void> _pickImages() async {
    const typeGroup = XTypeGroup(
      label: 'images',
      extensions: ['jpg', 'jpeg', 'png', 'webp'],
    );
    final files = await openFiles(acceptedTypeGroups: [typeGroup]);
    if (files.isEmpty) return;
    setState(() {
      _imagePaths
        ..clear()
        ..addAll(files.map((file) => file.path));
    });
  }

  List<int> _buildAvailableFloors(RoomManagementResponse data) {
    final floors =
        data.floors
            .map((floor) => floor.floorNumber)
            .where((floor) => floor > 0)
            .toSet()
            .toList()
          ..sort();

    final selectedFloor = _resolveInitialFloor(data, floors);
    if (!floors.contains(selectedFloor)) {
      floors.add(selectedFloor);
      floors.sort();
    }
    return floors.isEmpty ? [1] : floors;
  }

  int _resolveInitialFloor(RoomManagementResponse data, List<int> floors) {
    if (floors.isNotEmpty) return floors.last;
    return data.property.numberOfFloors > 0 ? data.property.numberOfFloors : 1;
  }

  String _suggestRoomName(RoomManagementResponse data, int floorNumber) {
    final sequences = data.floors
        .where((floor) => floor.floorNumber == floorNumber)
        .expand((floor) => floor.rooms)
        .map((room) => _extractRoomSequence(room.roomName, floorNumber));
    final maxSequence = sequences.isEmpty
        ? 0
        : sequences.reduce(
            (value, element) => value > element ? value : element,
          );
    return '$floorNumber${(maxSequence + 1).toString().padLeft(2, '0')}';
  }

  int _extractRoomSequence(String roomName, int floorNumber) {
    if (roomName.trim().isEmpty) return 0;
    final digits = RegExp(
      r'\d',
    ).allMatches(roomName).map((match) => match.group(0)).join();
    final floorPrefix = '$floorNumber';
    if (digits.length <= floorPrefix.length ||
        !digits.startsWith(floorPrefix)) {
      return 0;
    }
    return int.tryParse(digits.substring(floorPrefix.length)) ?? 0;
  }

  double _defaultRentForFloor(int floorNumber) {
    final rooms = widget.data.floors
        .where((floor) => floor.floorNumber == floorNumber)
        .expand((floor) => floor.rooms)
        .toList();
    if (rooms.isEmpty) return 2500000;
    return rooms.last.rentPrice;
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toString();
  }
}

class _FieldGrid extends StatelessWidget {
  const _FieldGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            children: [
              for (final child in children) ...[
                child,
                if (child != children.last) const SizedBox(height: 12),
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final child in children) ...[
              Expanded(child: child),
              if (child != children.last) const SizedBox(width: 12),
            ],
          ],
        );
      },
    );
  }
}

class _FloorChip extends StatelessWidget {
  const _FloorChip({required this.floor});

  final int floor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4ED),
        border: Border.all(color: const Color(0xFFFED7AA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.layers_outlined,
            color: Theme.of(context).colorScheme.primary,
            size: 18,
          ),
          const SizedBox(width: 6),
          Text(
            'Tang $floor',
            style: const TextStyle(
              color: Color(0xFFD46211),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

enum RoomFilter { all, available, occupied, maintenance }
