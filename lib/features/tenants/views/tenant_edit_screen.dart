import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../properties/view_models/properties_view_model.dart';
import '../../rooms/view_models/rooms_view_model.dart';
import '../models/tenant_models.dart';
import '../repositories/tenant_repository.dart';
import '../view_models/tenants_view_model.dart';

class TenantEditScreen extends ConsumerStatefulWidget {
  const TenantEditScreen({super.key, required this.tenantId});

  final int tenantId;

  @override
  ConsumerState<TenantEditScreen> createState() => _TenantEditScreenState();
}

class _TenantEditScreenState extends ConsumerState<TenantEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _identityController = TextEditingController();
  final _addressController = TextEditingController();
  int? _initializedTenantId;
  DateTime? _dateOfBirth;
  bool _isSaving = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _identityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tenant = ref.watch(tenantDetailProvider(widget.tenantId));

    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh sửa người thuê')),
      body: AsyncValueView<TenantDetail>(
        value: tenant,
        data: (detail) {
          _initialize(detail);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Thông tin người thuê',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Cập nhật thông tin cá nhân và thông tin liên hệ.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _fullNameController,
                          decoration: const InputDecoration(
                            labelText: 'Họ tên',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              _requiredMax(value, 150, 'Họ tên'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Số điện thoại',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              _requiredMax(value, 30, 'Số điện thoại'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: _email,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _identityController,
                          decoration: const InputDecoration(
                            labelText: 'CCCD/CMND',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              _requiredMax(value, 50, 'CCCD/CMND'),
                        ),
                        const SizedBox(height: 12),
                        _DateField(
                          value: _dateOfBirth,
                          onTap: _pickDateOfBirth,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressController,
                          decoration: const InputDecoration(
                            labelText: 'Địa chỉ thường trú',
                            prefixIcon: Icon(Icons.home_outlined),
                          ),
                          minLines: 3,
                          maxLines: 5,
                          textInputAction: TextInputAction.newline,
                          validator: _required,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isSaving ? null : () => _submit(detail),
                icon: _isSaving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: const Text('Lưu thay đổi'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _isSaving
                    ? null
                    : () => context.go('/app/tenants/${detail.tenantId}'),
                child: const Text('Hủy'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _initialize(TenantDetail detail) {
    if (_initializedTenantId == detail.tenantId) return;
    _initializedTenantId = detail.tenantId;
    _fullNameController.text = detail.fullName;
    _phoneController.text = detail.phone ?? '';
    _emailController.text = detail.email ?? '';
    _identityController.text = detail.identityNo ?? '';
    _addressController.text = detail.permanentAddress ?? '';
    _dateOfBirth = detail.dateOfBirth;
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: now,
      initialDate: _dateOfBirth ?? DateTime(2000),
    );
    if (picked == null) return;
    setState(() => _dateOfBirth = picked);
  }

  Future<void> _submit(TenantDetail detail) async {
    if (!_formKey.currentState!.validate()) return;
    final birthDate = _dateOfBirth;
    if (birthDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ngày sinh là bắt buộc.')));
      return;
    }

    setState(() => _isSaving = true);
    try {
      final updated = await ref
          .read(tenantRepositoryProvider)
          .updateTenant(
            detail.tenantId,
            UpdateTenantRequest(
              fullName: _fullNameController.text,
              phone: _phoneController.text,
              email: _emailController.text,
              identityNo: _identityController.text,
              dateOfBirth: birthDate,
              permanentAddress: _addressController.text,
            ),
          );
      _refreshRelatedProviders(ref, detail, updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật thông tin người thuê.')),
      );
      context.go('/app/tenants/${updated.tenantId}');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _refreshRelatedProviders(
    WidgetRef ref,
    TenantDetail oldDetail,
    TenantDetail updated,
  ) {
    ref.invalidate(tenantDetailProvider(updated.tenantId));
    ref.invalidate(tenantsProvider);

    final contexts = [...oldDetail.roomContexts, ...updated.roomContexts];
    final propertyIds = contexts.map((item) => item.propertyId).toSet();
    final rooms = contexts
        .map((item) => (propertyId: item.propertyId, roomId: item.roomId))
        .toSet();

    for (final propertyId in propertyIds) {
      ref.invalidate(propertyTenantsProvider(propertyId));
      ref.invalidate(propertyRoomsProvider(propertyId));
    }
    for (final room in rooms) {
      ref.invalidate(roomDetailProvider(room));
    }
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.value, required this.onTap});

  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Ngày sinh',
          prefixIcon: Icon(Icons.cake_outlined),
          border: OutlineInputBorder(),
        ),
        child: Text(value == null ? 'Chọn ngày sinh' : _dateLabel(value!)),
      ),
    );
  }
}

String? _required(String? value) {
  return value == null || value.trim().isEmpty ? 'Bắt buộc' : null;
}

String? _requiredMax(String? value, int maxLength, String label) {
  final required = _required(value);
  if (required != null) return required;
  return value!.trim().length > maxLength
      ? '$label tối đa $maxLength ký tự'
      : null;
}

String? _email(String? value) {
  final required = _requiredMax(value, 256, 'Email');
  if (required != null) return required;
  final email = value!.trim();
  final isValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  return isValid ? null : 'Email không hợp lệ';
}

String _dateLabel(DateTime value) {
  return '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/'
      '${value.year}';
}
