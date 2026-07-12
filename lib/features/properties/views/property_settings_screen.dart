import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/section_header.dart';
import '../../rooms/models/room_models.dart';
import '../models/property_models.dart';
import '../repositories/property_repository.dart';
import '../view_models/properties_view_model.dart';

class PropertySettingsScreen extends ConsumerStatefulWidget {
  const PropertySettingsScreen({super.key, required this.propertyId});

  final int propertyId;

  @override
  ConsumerState<PropertySettingsScreen> createState() =>
      _PropertySettingsScreenState();
}

class _PropertySettingsScreenState
    extends ConsumerState<PropertySettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(propertyRoomsProvider(widget.propertyId));
    final fees = ref.watch(propertyFeeSettingsProvider(widget.propertyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt khu trọ'),
        leading: IconButton(
          tooltip: 'Quay lại',
          onPressed: _cancel,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: AsyncValueView<RoomManagementResponse>(
        value: rooms,
        data: (data) {
          _initialize(data.property);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _InfoForm(
                formKey: _formKey,
                nameController: _nameController,
                addressController: _addressController,
                descriptionController: _descriptionController,
                isSaving: _isSaving,
                onSave: () => _saveProperty(data.property),
                onCancel: _cancel,
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Phí mặc định',
                        subtitle: 'Áp dụng cho các phòng trong khu trọ',
                        action: FilledButton.icon(
                          onPressed: () => _openFeeDialog(),
                          icon: const Icon(Icons.add),
                          label: const Text('Phí'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      AsyncValueView<List<PropertyFeeSetting>>(
                        value: fees,
                        data: (items) {
                          if (items.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(
                                child: Text('Chưa có cấu hình phí mặc định.'),
                              ),
                            );
                          }
                          return Column(
                            children: [
                              for (final fee in items)
                                _FeeTile(
                                  fee: fee,
                                  onEdit: () => _openFeeDialog(fee: fee),
                                  onDelete: () => _deleteFee(fee),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _initialize(RoomPropertyHeader property) {
    if (_initialized) return;
    _initialized = true;
    _nameController.text = property.name;
    _addressController.text = property.address;
    _descriptionController.text = property.description;
  }

  Future<void> _saveProperty(RoomPropertyHeader property) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(propertyRepositoryProvider)
          .updateProperty(
            widget.propertyId,
            PropertyRequest(
              name: _nameController.text.trim(),
              address: _addressController.text.trim(),
              description: _descriptionController.text.trim().isEmpty
                  ? null
                  : _descriptionController.text.trim(),
            ),
          );
      ref.invalidate(propertiesProvider);
      ref.invalidate(propertyRoomsProvider(widget.propertyId));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã cập nhật khu trọ')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _openFeeDialog({PropertyFeeSetting? fee}) async {
    final request = await showDialog<PropertyFeeSettingRequest>(
      context: context,
      builder: (_) => _PropertyFeeDialog(fee: fee),
    );
    if (request == null || !mounted) return;

    try {
      if (fee == null) {
        await ref
            .read(propertyRepositoryProvider)
            .addFeeSetting(widget.propertyId, request);
      } else {
        await ref
            .read(propertyRepositoryProvider)
            .updateFeeSetting(widget.propertyId, fee.feeSettingId, request);
      }
      ref.invalidate(propertyFeeSettingsProvider(widget.propertyId));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã lưu cấu hình phí')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _deleteFee(PropertyFeeSetting fee) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Xóa cấu hình phí?'),
            content: Text(fee.feeTypeName),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Xóa'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;

    try {
      await ref
          .read(propertyRepositoryProvider)
          .deleteFeeSetting(widget.propertyId, fee.feeSettingId);
      ref.invalidate(propertyFeeSettingsProvider(widget.propertyId));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _cancel() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/app/properties/${widget.propertyId}');
  }
}

class _InfoForm extends StatelessWidget {
  const _InfoForm({
    required this.formKey,
    required this.nameController,
    required this.addressController,
    required this.descriptionController,
    required this.isSaving,
    required this.onSave,
    required this.onCancel,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController addressController;
  final TextEditingController descriptionController;
  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Thông tin khu trọ',
                subtitle: 'Cập nhật tên, địa chỉ và mô tả',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên khu trọ'),
                validator: _required,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Địa chỉ'),
                validator: _required,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                minLines: 2,
                maxLines: 4,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: isSaving ? null : onCancel,
                      child: const Text('Hủy'),
                    ),
                    FilledButton.icon(
                      onPressed: isSaving ? null : onSave,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Lưu'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeeTile extends StatelessWidget {
  const _FeeTile({
    required this.fee,
    required this.onEdit,
    required this.onDelete,
  });

  final PropertyFeeSetting fee;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(fee.feeTypeName),
      subtitle: Text(fee.calculationMethod),
      trailing: Wrap(
        spacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            fee.unitPrice > 0
                ? fee.unitPrice.toStringAsFixed(0)
                : fee.baseAmount.toStringAsFixed(0),
          ),
          IconButton(
            tooltip: 'Sửa',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Xóa',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _PropertyFeeDialog extends StatefulWidget {
  const _PropertyFeeDialog({this.fee});

  final PropertyFeeSetting? fee;

  @override
  State<_PropertyFeeDialog> createState() => _PropertyFeeDialogState();
}

class _PropertyFeeDialogState extends State<_PropertyFeeDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _feeTypeIdController;
  late final TextEditingController _unitController;
  late final TextEditingController _baseController;
  String _method = 'per_room';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.fee?.feeTypeName);
    _feeTypeIdController = TextEditingController(
      text: widget.fee?.feeTypeId == null ? '0' : '${widget.fee!.feeTypeId}',
    );
    _unitController = TextEditingController(
      text: widget.fee?.unitPrice.toStringAsFixed(0) ?? '0',
    );
    _baseController = TextEditingController(
      text: widget.fee?.baseAmount.toStringAsFixed(0) ?? '0',
    );
    _method = widget.fee?.calculationMethod ?? 'per_room';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _feeTypeIdController.dispose();
    _unitController.dispose();
    _baseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.fee == null ? 'Thêm phí' : 'Sửa phí'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên phí'),
                validator: _required,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _feeTypeIdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Fee type ID (0 nếu tạo tên mới)',
                ),
                validator: _nonNegativeInt,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: const InputDecoration(labelText: 'Cách tính'),
                items: const [
                  DropdownMenuItem(value: 'per_room', child: Text('Per room')),
                  DropdownMenuItem(
                    value: 'per_person',
                    child: Text('Per person'),
                  ),
                  DropdownMenuItem(
                    value: 'per_usage',
                    child: Text('Per usage'),
                  ),
                ],
                onChanged: (value) => _method = value ?? 'per_room',
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _unitController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Đơn giá'),
                validator: _nonNegativeNumber,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _baseController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Phí cố định'),
                validator: _nonNegativeNumber,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final feeTypeId = int.parse(_feeTypeIdController.text.trim());
            Navigator.pop(
              context,
              PropertyFeeSettingRequest(
                feeSettingId: widget.fee?.feeSettingId,
                feeTypeId: feeTypeId,
                newFeeTypeName: feeTypeId == 0
                    ? _nameController.text.trim()
                    : null,
                calculationMethod: _method,
                unitPrice: double.parse(_unitController.text.trim()),
                baseAmount: double.parse(_baseController.text.trim()),
              ),
            );
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}

String? _required(String? value) {
  return value == null || value.trim().isEmpty ? 'Bắt buộc' : null;
}

String? _nonNegativeInt(String? value) {
  final parsed = int.tryParse(value?.trim() ?? '');
  return parsed == null || parsed < 0 ? 'Nhập số không âm' : null;
}

String? _nonNegativeNumber(String? value) {
  final parsed = double.tryParse(value?.trim() ?? '');
  return parsed == null || parsed < 0 ? 'Nhập số không âm' : null;
}
