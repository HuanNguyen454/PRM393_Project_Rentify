import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/maintenance_models.dart';
import '../view_models/maintenance_view_model.dart';

class MaintenanceCreateScreen extends ConsumerStatefulWidget {
  const MaintenanceCreateScreen({super.key});

  @override
  ConsumerState<MaintenanceCreateScreen> createState() =>
      _MaintenanceCreateScreenState();
}

class _MaintenanceCreateScreenState
    extends ConsumerState<MaintenanceCreateScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  String? _selectedProperty;
  String? _selectedRoom;
  String? _selectedFurniture;

  MaintenancePriority _selectedPriority =
      MaintenancePriority.normal;

  bool _isSubmitting = false;

  final List<String> _properties = [
    'Rentify Apartment',
    'Sunrise House',
    'Green Motel',
  ];

  final Map<String, List<String>> _roomsByProperty = {
    'Rentify Apartment': [
      'Phòng 101',
      'Phòng 105',
      'Phòng 302',
    ],
    'Sunrise House': [
      'Phòng 201',
      'Phòng 305',
    ],
    'Green Motel': [
      'Phòng A01',
      'Phòng A12',
    ],
  };

  final Map<String, List<String>> _furnitureByRoom = {
    'Phòng 101': ['Máy lạnh', 'Giường', 'Tủ quần áo'],
    'Phòng 105': ['Đèn trần', 'Bàn học'],
    'Phòng 302': ['Máy lạnh Panasonic', 'Tủ lạnh'],
    'Phòng 201': ['Vòi nước', 'Máy nước nóng'],
    'Phòng 305': ['Ổ điện', 'Quạt trần'],
    'Phòng A01': ['Giường', 'Cửa sổ'],
    'Phòng A12': ['Khóa cửa', 'Máy lạnh'],
  };

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableRooms = _selectedProperty == null
        ? const <String>[]
        : _roomsByProperty[_selectedProperty] ?? const <String>[];

    final availableFurniture = _selectedRoom == null
        ? const <String>[]
        : _furnitureByRoom[_selectedRoom] ?? const <String>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo yêu cầu sửa chữa'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedProperty,
              decoration: const InputDecoration(
                labelText: 'Tòa nhà',
                prefixIcon: Icon(Icons.apartment_outlined),
              ),
              items: _properties
                  .map(
                    (property) => DropdownMenuItem(
                  value: property,
                  child: Text(property),
                ),
              )
                  .toList(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng chọn tòa nhà.';
                }

                return null;
              },
              onChanged: (value) {
                setState(() {
                  _selectedProperty = value;
                  _selectedRoom = null;
                  _selectedFurniture = null;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedRoom,
              decoration: const InputDecoration(
                labelText: 'Phòng',
                prefixIcon: Icon(Icons.meeting_room_outlined),
              ),
              items: availableRooms
                  .map(
                    (room) => DropdownMenuItem(
                  value: room,
                  child: Text(room),
                ),
              )
                  .toList(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng chọn phòng.';
                }

                return null;
              },
              onChanged: _selectedProperty == null
                  ? null
                  : (value) {
                setState(() {
                  _selectedRoom = value;
                  _selectedFurniture = null;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: _selectedFurniture,
              decoration: const InputDecoration(
                labelText: 'Nội thất liên quan',
                prefixIcon: Icon(Icons.chair_outlined),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Không liên quan nội thất'),
                ),
                ...availableFurniture.map(
                      (furniture) => DropdownMenuItem<String?>(
                    value: furniture,
                    child: Text(furniture),
                  ),
                ),
              ],
              onChanged: _selectedRoom == null
                  ? null
                  : (value) {
                setState(() {
                  _selectedFurniture = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Tiêu đề',
                prefixIcon: Icon(Icons.title),
                hintText: 'Ví dụ: Máy lạnh không hoạt động',
              ),
              validator: (value) {
                final title = value?.trim() ?? '';

                if (title.isEmpty) {
                  return 'Vui lòng nhập tiêu đề.';
                }

                if (title.length < 5) {
                  return 'Tiêu đề phải có ít nhất 5 ký tự.';
                }

                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              minLines: 4,
              maxLines: 7,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Mô tả sự cố',
                alignLabelWithHint: true,
                hintText: 'Mô tả tình trạng hư hỏng...',
              ),
              validator: (value) {
                final description = value?.trim() ?? '';

                if (description.isEmpty) {
                  return 'Vui lòng nhập mô tả.';
                }

                if (description.length < 10) {
                  return 'Mô tả phải có ít nhất 10 ký tự.';
                }

                return null;
              },
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<MaintenancePriority>(
              initialValue: _selectedPriority,
              decoration: const InputDecoration(
                labelText: 'Mức độ ưu tiên',
                prefixIcon: Icon(Icons.priority_high),
              ),
              items: MaintenancePriority.values
                  .map(
                    (priority) => DropdownMenuItem(
                  value: priority,
                  child: Text(priority.label),
                ),
              )
                  .toList(),
              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  _selectedPriority = value;
                });
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : _submit,
              icon: _isSubmitting
                  ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Icon(Icons.send_outlined),
              label: Text(
                _isSubmitting ? 'Đang tạo...' : 'Tạo yêu cầu',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid ||
        _selectedProperty == null ||
        _selectedRoom == null) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final repository = ref.read(maintenanceRepositoryProvider);

      await repository.createRequest(
        CreateMaintenanceRequest(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          propertyName: _selectedProperty!,
          roomName: _selectedRoom!,
          furnitureName: _selectedFurniture,
          priority: _selectedPriority,
        ),
      );

      ref.invalidate(maintenanceRequestsProvider);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tạo yêu cầu sửa chữa thành công.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể tạo yêu cầu: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}