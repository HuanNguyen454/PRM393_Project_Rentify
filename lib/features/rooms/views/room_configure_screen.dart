import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/section_header.dart';
import '../models/room_models.dart';
import '../repositories/room_repository.dart';
import '../view_models/rooms_view_model.dart';

class RoomConfigureScreen extends ConsumerStatefulWidget {
  const RoomConfigureScreen({
    super.key,
    required this.propertyId,
    this.propertyName,
  });

  final int propertyId;
  final String? propertyName;

  @override
  ConsumerState<RoomConfigureScreen> createState() =>
      _RoomConfigureScreenState();
}

class _RoomConfigureScreenState extends ConsumerState<RoomConfigureScreen> {
  final _formKey = GlobalKey<FormState>();
  final _floorController = TextEditingController(text: '1');
  final _defaultRoomsController = TextEditingController(text: '5');
  final _rentController = TextEditingController(text: '2500000');
  final _roomControllers = <TextEditingController>[];
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _setFloorCount(1, defaultRooms: 5);
  }

  @override
  void dispose() {
    _floorController.dispose();
    _defaultRoomsController.dispose();
    _rentController.dispose();
    for (final controller in _roomControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(roomsProvider(widget.propertyId));

    return Scaffold(
      appBar: AppBar(title: const Text('Cấu hình phòng')),
      body: AsyncValueView<RoomManagementResponse>(
        value: rooms,
        data: (data) {
          _initializeFromData(data);
          final isUpdateMode = data.stats.totalRooms > 0;
          final propertyName = widget.propertyName ?? data.property.name;

          return AutofillGroup(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Header(propertyName: propertyName, isUpdateMode: isUpdateMode),
                const SizedBox(height: 14),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _StructureCard(
                        floorController: _floorController,
                        defaultRoomsController: _defaultRoomsController,
                        onFloorChanged: _handleFloorChanged,
                        onDefaultRoomsChanged: _applyDefaultRooms,
                      ),
                      const SizedBox(height: 12),
                      _FloorConfigCard(
                        controllers: _roomControllers,
                        isUpdateMode: isUpdateMode,
                      ),
                      const SizedBox(height: 12),
                      _RentCard(controller: _rentController),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _RulesCard(roomsPerFloor: _roomsPerFloor),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _isSaving ? null : () => _submit(isUpdateMode),
                  icon: _isSaving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.meeting_room_outlined),
                  label: Text(isUpdateMode ? 'Cập nhật cấu trúc' : 'Tạo phòng'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _isSaving
                      ? null
                      : () => context.go(
                          '/app/properties/${widget.propertyId}/rooms',
                        ),
                  child: const Text('Hủy'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<int> get _roomsPerFloor {
    return _roomControllers
        .map((controller) => int.tryParse(controller.text.trim()) ?? 0)
        .toList();
  }

  void _initializeFromData(RoomManagementResponse data) {
    if (_initialized) return;
    _initialized = true;

    if (data.floors.isEmpty) return;

    final floorCount = data.floors
        .map((floor) => floor.floorNumber)
        .fold<int>(1, (max, value) => value > max ? value : max);
    final counts = List<int>.filled(floorCount, 0);
    for (final floor in data.floors) {
      if (floor.floorNumber > 0 && floor.floorNumber <= floorCount) {
        counts[floor.floorNumber - 1] = floor.rooms.length;
      }
    }
    final firstRent = data.allRooms.isEmpty
        ? 2500000
        : data.allRooms.first.rentPrice;

    _floorController.text = '$floorCount';
    _defaultRoomsController.text = '${counts.firstOrNull ?? 5}';
    _rentController.text = firstRent.toStringAsFixed(0);
    _replaceRoomControllers(counts);
  }

  void _handleFloorChanged(String value) {
    final count = int.tryParse(value.trim());
    if (count == null || count < 1 || count > 50) return;
    _setFloorCount(
      count,
      defaultRooms: int.tryParse(_defaultRoomsController.text.trim()) ?? 1,
    );
  }

  void _applyDefaultRooms(String value) {
    final count = int.tryParse(value.trim());
    if (count == null || count < 1 || count > 50) return;
    setState(() {
      for (final controller in _roomControllers) {
        controller.text = '$count';
      }
    });
  }

  void _setFloorCount(int count, {required int defaultRooms}) {
    setState(() {
      while (_roomControllers.length < count) {
        _roomControllers.add(TextEditingController(text: '$defaultRooms'));
      }
      while (_roomControllers.length > count) {
        _roomControllers.removeLast().dispose();
      }
    });
  }

  void _replaceRoomControllers(List<int> counts) {
    for (final controller in _roomControllers) {
      controller.dispose();
    }
    _roomControllers
      ..clear()
      ..addAll(counts.map((count) => TextEditingController(text: '$count')));
  }

  Future<void> _submit(bool isUpdateMode) async {
    if (!_formKey.currentState!.validate()) return;
    final roomsPerFloor = _roomsPerFloor;
    if (isUpdateMode && roomsPerFloor.every((count) => count == 0)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cần giữ ít nhất 1 phòng.')));
      return;
    }

    setState(() => _isSaving = true);
    try {
      final result = await ref
          .read(roomRepositoryProvider)
          .configureRooms(
            widget.propertyId,
            RoomStructureRequest(
              numberOfFloors: int.parse(_floorController.text.trim()),
              roomsPerFloor: roomsPerFloor,
              defaultRentPrice: double.parse(_rentController.text.trim()),
            ),
            isUpdateMode: isUpdateMode,
          );
      ref.invalidate(roomsProvider(widget.propertyId));
      if (!mounted) return;
      final message = isUpdateMode
          ? 'Đã cập nhật: thêm ${result.createdCount}, xóa ${result.deletedCount}.'
          : 'Đã tạo ${result.createdCount} phòng.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      context.go('/app/properties/${widget.propertyId}/rooms');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.propertyName, required this.isUpdateMode});

  final String propertyName;
  final bool isUpdateMode;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.apartment_outlined, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    propertyName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isUpdateMode
                        ? 'Cập nhật cấu trúc phòng hiện có'
                        : 'Tạo phòng ban đầu cho khu trọ mới',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StructureCard extends StatelessWidget {
  const _StructureCard({
    required this.floorController,
    required this.defaultRoomsController,
    required this.onFloorChanged,
    required this.onDefaultRoomsChanged,
  });

  final TextEditingController floorController;
  final TextEditingController defaultRoomsController;
  final ValueChanged<String> onFloorChanged;
  final ValueChanged<String> onDefaultRoomsChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Cấu trúc tòa nhà',
              subtitle: 'Nhập số tầng và số phòng mặc định mỗi tầng',
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _NumberField(
                    controller: floorController,
                    label: 'Số tầng',
                    onChanged: onFloorChanged,
                    validator: _floorValidator,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _NumberField(
                    controller: defaultRoomsController,
                    label: 'Số phòng mặc định mỗi tầng',
                    onChanged: onDefaultRoomsChanged,
                    validator: _positiveRoomValidator,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FloorConfigCard extends StatelessWidget {
  const _FloorConfigCard({
    required this.controllers,
    required this.isUpdateMode,
  });

  final List<TextEditingController> controllers;
  final bool isUpdateMode;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Cấu hình chi tiết từng tầng',
              subtitle: 'Có thể chỉnh riêng số phòng cho từng tầng',
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < controllers.length; index++) ...[
              _FloorRow(
                floorNumber: index + 1,
                controller: controllers[index],
                validator: isUpdateMode
                    ? _nonNegativeRoomValidator
                    : _positiveRoomValidator,
              ),
              if (index != controllers.length - 1) const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _FloorRow extends StatelessWidget {
  const _FloorRow({
    required this.floorNumber,
    required this.controller,
    required this.validator,
  });

  final int floorNumber;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(child: Text('$floorNumber')),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Tầng $floorNumber',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        SizedBox(
          width: 120,
          child: _NumberField(
            controller: controller,
            label: 'Số phòng',
            validator: validator,
          ),
        ),
      ],
    );
  }
}

class _RentCard extends StatelessWidget {
  const _RentCard({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _NumberField(
          controller: controller,
          label: 'Giá thuê mặc định',
          suffixText: 'VND',
          validator: _rentValidator,
        ),
      ),
    );
  }
}

class _RulesCard extends StatelessWidget {
  const _RulesCard({required this.roomsPerFloor});

  final List<int> roomsPerFloor;

  @override
  Widget build(BuildContext context) {
    final examples = <String>[];
    for (
      var floor = roomsPerFloor.length;
      floor >= 1 && examples.length < 2;
      floor--
    ) {
      final roomCount = roomsPerFloor[floor - 1];
      if (roomCount > 0) {
        examples.add(
          'Tầng $floor, phòng $roomCount -> $floor${roomCount.toString().padLeft(2, '0')}',
        );
      }
    }

    return Card(
      color: const Color(0xFFFFE1D2),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Quy tắc đánh số',
              subtitle: 'Hệ thống dùng định dạng [Tầng][Phòng]',
            ),
            const SizedBox(height: 10),
            if (examples.isEmpty)
              const Text('Chưa có phòng để minh họa.')
            else
              for (final example in examples) ...[
                Text(
                  example,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
              ],
          ],
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.validator,
    this.suffixText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? suffixText;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enableInteractiveSelection: true,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label, suffixText: suffixText),
      validator: validator,
      onChanged: onChanged,
    );
  }
}

String? _floorValidator(String? value) {
  final parsed = int.tryParse(value?.trim() ?? '');
  return parsed == null || parsed < 1 || parsed > 50
      ? 'Nhập từ 1 đến 50'
      : null;
}

String? _positiveRoomValidator(String? value) {
  final parsed = int.tryParse(value?.trim() ?? '');
  return parsed == null || parsed < 1 || parsed > 50
      ? 'Nhập từ 1 đến 50'
      : null;
}

String? _nonNegativeRoomValidator(String? value) {
  final parsed = int.tryParse(value?.trim() ?? '');
  return parsed == null || parsed < 0 || parsed > 50
      ? 'Nháp tu 0 den 50'
      : null;
}

String? _rentValidator(String? value) {
  final parsed = double.tryParse(value?.trim() ?? '');
  return parsed == null || parsed <= 0 ? 'Giá thuê phải lớn hơn 0' : null;
}
