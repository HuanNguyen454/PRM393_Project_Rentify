import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../models/contract_models.dart';
import '../repositories/contract_repository.dart';
import '../view_models/contracts_view_model.dart';

class ContractRenewScreen extends ConsumerStatefulWidget {
  const ContractRenewScreen({super.key, required this.contractId});

  final int contractId;

  @override
  ConsumerState<ContractRenewScreen> createState() =>
      _ContractRenewScreenState();
}

class _ContractRenewScreenState extends ConsumerState<ContractRenewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _depositController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  final Set<int> _selectedOccupants = {};
  var _initialized = false;
  var _submitting = false;

  @override
  void dispose() {
    _depositController.dispose();
    super.dispose();
  }

  void _bootstrap(ContractDetail detail) {
    if (_initialized) return;
    final currentEnd = parseContractDate(detail.endDate) ?? DateTime.now();
    _startDate = currentEnd.add(const Duration(days: 1));
    _endDate = DateTime(
      currentEnd.year + 1,
      currentEnd.month,
      currentEnd.day,
    );
    _depositController.text = detail.depositAmount.toStringAsFixed(0);
    _selectedOccupants
      ..clear()
      ..addAll(
        detail.occupantTenantIds.isEmpty
            ? [detail.tenantId]
            : detail.occupantTenantIds,
      );
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(contractDetailProvider(widget.contractId));

    return Scaffold(
      appBar: AppBar(title: const Text('Gia hạn hợp đồng')),
      body: AsyncValueView<ContractDetail>(
        value: detail,
        data: (data) {
          if (!_initialized) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _initialized) return;
              setState(() => _bootstrap(data));
            });
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gia hạn hợp đồng - Phòng ${data.roomName}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hợp đồng hiện tại của ${data.tenantName} se het han '
                          'va tao hợp đồng moi noi tiep. Ngày kết thúc hien tai: '
                          '${formatContractDate(data.endDate)}.',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ngày bắt đầu'),
                  subtitle: Text(
                    _startDate == null
                        ? 'Chọn ngày'
                        : formatContractDate(toApiDate(_startDate!)),
                  ),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: () => _pickDate(isStart: true),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ngày kết thúc'),
                  subtitle: Text(
                    _endDate == null
                        ? 'Chọn ngày'
                        : formatContractDate(toApiDate(_endDate!)),
                  ),
                  trailing: const Icon(Icons.event_outlined),
                  onTap: () => _pickDate(isStart: false),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _depositController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tiền cọc',
                    suffixText: 'VND',
                  ),
                  validator: (value) {
                    final amount = double.tryParse(value?.trim() ?? '');
                    if (amount == null || amount < 0) {
                      return 'Tiền cọc không hợp lệ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'Người ở trong hợp đồng mới',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (data.occupants.isEmpty)
                  CheckboxListTile(
                    value: _selectedOccupants.contains(data.tenantId),
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedOccupants.add(data.tenantId);
                        } else {
                          _selectedOccupants.remove(data.tenantId);
                        }
                      });
                    },
                    title: Text(data.tenantName),
                    controlAffinity: ListTileControlAffinity.leading,
                  )
                else
                  for (final occupant in data.occupants)
                    CheckboxListTile(
                      value: _selectedOccupants.contains(occupant.tenantId),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            _selectedOccupants.add(occupant.tenantId);
                          } else {
                            _selectedOccupants.remove(occupant.tenantId);
                          }
                        });
                      },
                      title: Text(occupant.tenantName),
                      subtitle: occupant.isPrimary
                          ? const Text('Đại diện hợp đồng')
                          : null,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _submitting
                            ? null
                            : () => context.pop(),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _submitting
                            ? null
                            : () => _submit(data),
                        child: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Gia hạn'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = (isStart ? _startDate : _endDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _submit(ContractDetail detail) async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn đầy đủ ngày.')),
      );
      return;
    }
    if (_endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ngày kết thúc phải sau ngày bắt đầu.'),
        ),
      );
      return;
    }
    if (_selectedOccupants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chọn ít nhất 1 người ở.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await ref
          .read(contractRepositoryProvider)
          .renewContract(
            widget.contractId,
            RenewContractRequest(
              depositAmount: double.parse(_depositController.text.trim()),
              startDate: toApiDate(_startDate!),
              endDate: toApiDate(_endDate!),
              occupantTenantIds: _selectedOccupants.toList(),
            ),
          );
      ref.invalidate(contractsProvider);
      ref.invalidate(contractDetailProvider(widget.contractId));
      if (result.contractId != null) {
        ref.invalidate(contractDetailProvider(result.contractId!));
      }
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.message)));
      if (result.contractId != null) {
        context.go('/app/contracts/${result.contractId}');
      } else {
        context.pop();
      }
    } on AppException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
