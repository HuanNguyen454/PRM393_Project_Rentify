import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../models/room_models.dart';

class RoomFormDialog extends StatefulWidget {
  const RoomFormDialog({super.key, required this.data});

  final RoomManagementResponse data;

  @override
  State<RoomFormDialog> createState() => _RoomFormDialogState();
}

class _RoomFormDialogState extends State<RoomFormDialog> {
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
    final suggestion = _suggestedNamesByFloor[_selectedFloor] ?? '';

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: size.width * 0.8,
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
                              'Tạo phòng',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Chọn tầng hien co, dat ten phòng va tai anh phòng neu co.',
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
                                        child: Text('Tầng $floor'),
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
                                  labelText: 'Tên phòng mới',
                                  hintText: suggestion.isEmpty
                                      ? 'Ví dụ: 101 hoac VIP 1'
                                      : 'Ví dụ: $suggestion hoac VIP 1',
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
                                  labelText: 'Giá thuê (VND/tháng)',
                                  prefixIcon: Icon(Icons.payments_outlined),
                                  suffixText: 'VND',
                                ),
                                validator: _rentPrice,
                              ),
                              TextFormField(
                                controller: _maxController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Số người ở tối đa',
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
                                    'Tên gợi ý cho tầng $_selectedFloor: ${suggestion.isEmpty ? '101' : suggestion}',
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
                                    ? 'Chọn ảnh phòng'
                                    : '${_imagePaths.length} ảnh đã chọn',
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
                        child: const Text('Hủy'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Xác nhận thêm'),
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
    if (trimmed.isEmpty) return 'Tên phòng mới là bắt buộc';
    if (trimmed.length > 50) return 'Tên phòng tối đa 50 ký tự';
    return null;
  }

  String? _rentPrice(String? value) {
    final parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null) return 'Nhập giá thuê hợp lệ';
    if (parsed < 100000 || parsed > 999999999) {
      return 'Giá thuê phải trong khoảng 100000 den 999999999';
    }
    return null;
  }

  String? _maxOccupants(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null) return 'Nhập số người hợp lệ';
    if (parsed < 1 || parsed > 20) {
      return 'Số người ở tối đa phải trong khoảng 1 den 20';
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
            'Tầng $floor',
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
