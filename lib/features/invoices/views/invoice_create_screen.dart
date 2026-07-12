import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/section_header.dart';
import '../models/invoice_models.dart';
import '../repositories/invoice_repository.dart';
import '../view_models/invoices_view_model.dart';

class InvoiceCreateScreen extends ConsumerStatefulWidget {
  const InvoiceCreateScreen({
    super.key,
    required this.roomId,
    this.periodMonth,
  });

  final int roomId;
  final int? periodMonth;

  @override
  ConsumerState<InvoiceCreateScreen> createState() =>
      _InvoiceCreateScreenState();
}

class _InvoiceCreateScreenState extends ConsumerState<InvoiceCreateScreen> {
  final _extraDescController = TextEditingController();
  final _extraAmountController = TextEditingController();
  final List<ExtraCharge> _extras = [];
  final Map<int, TextEditingController> _prevControllers = {};
  final Map<int, TextEditingController> _currControllers = {};
  final Map<int, TextEditingController> _qtyControllers = {};
  DateTime? _dueDate;
  var _bootstrapped = false;
  var _submitting = false;
  List<InvoiceFeeItem> _feeItems = const [];

  @override
  void dispose() {
    _extraDescController.dispose();
    _extraAmountController.dispose();
    for (final controller in _prevControllers.values) {
      controller.dispose();
    }
    for (final controller in _currControllers.values) {
      controller.dispose();
    }
    for (final controller in _qtyControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _bootstrap(CreateInvoiceOptions options) {
    if (_bootstrapped) return;
    _dueDate = parseInvoiceDate(options.suggestedDueDate) ?? DateTime.now();
    _feeItems = options.feeItems;
    for (final fee in options.feeItems) {
      _prevControllers[fee.feeTypeId] = TextEditingController(
        text: '${fee.previousReading ?? 0}',
      );
      _currControllers[fee.feeTypeId] = TextEditingController(
        text: '${fee.currentReading ?? fee.previousReading ?? 0}',
      );
      _qtyControllers[fee.feeTypeId] = TextEditingController(
        text: '${fee.quantity ?? 1}',
      );
    }
    _bootstrapped = true;
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(
      invoiceCreateOptionsProvider((
        roomId: widget.roomId,
        periodMonth: widget.periodMonth,
      )),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Tạo hóa đơn')),
      body: AsyncValueView<CreateInvoiceOptions>(
        value: options,
        data: (data) {
          if (!_bootstrapped) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _bootstrapped) return;
              setState(() => _bootstrap(data));
            });
          }

          if (data.existingInvoiceId != null && !data.canCreate) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      data.blockingReason ??
                          'Phòng này đã có hóa đơn cho kỳ ${data.periodLabel}.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.go(
                        '/app/invoices/${data.existingInvoiceId}',
                      ),
                      child: const Text('Xem hóa đơn hiện có'),
                    ),
                  ],
                ),
              ),
            );
          }

          final estimated =
              data.rentPrice +
              _currentFees().fold<double>(
                0,
                (sum, item) => sum + item.estimatedAmount,
              ) +
              _extras.fold<double>(0, (sum, item) => sum + item.amount);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phòng ${data.roomName}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text('Kỳ: ${data.periodLabel}'),
                      Text('Tiền phòng: ${formatInvoiceMoney(data.rentPrice)}'),
                      if (data.blockingReason != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            data.blockingReason!,
                            style: const TextStyle(color: Color(0xFFB45309)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Hạn thanh toán'),
                subtitle: Text(
                  _dueDate == null
                      ? 'Chọn ngày'
                      : formatInvoiceDate(toInvoiceApiDate(_dueDate!)),
                ),
                trailing: const Icon(Icons.event_outlined),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dueDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked == null) return;
                  setState(() => _dueDate = picked);
                },
              ),
              const SizedBox(height: 8),
              const SectionHeader(title: 'Các khoản phí'),
              const SizedBox(height: 8),
              for (final fee in _feeItems.isEmpty ? data.feeItems : _feeItems)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fee.feeTypeName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Phương thức: ${fee.calculationMethod} · Ước tính: ${formatInvoiceMoney(_estimateFee(fee))}',
                        ),
                        const SizedBox(height: 8),
                        if (fee.calculationMethod.toLowerCase() == 'meter')
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _prevControllers[fee.feeTypeId],
                                  enabled: !fee.isReadingLocked,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Chỉ số cũ',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _currControllers[fee.feeTypeId],
                                  enabled: !fee.isReadingLocked,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Chỉ số mới',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ],
                          )
                        else if (fee.calculationMethod.toLowerCase() ==
                            'per_person')
                          TextField(
                            controller: _qtyControllers[fee.feeTypeId],
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Số người',
                            ),
                            onChanged: (_) => setState(() {}),
                          )
                        else
                          Text(
                            'Số tiền: ${formatInvoiceMoney(fee.baseAmount)}',
                          ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              const SectionHeader(title: 'Phụ thu thêm'),
              const SizedBox(height: 8),
              TextField(
                controller: _extraDescController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _extraAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Số tiền',
                  suffixText: 'VND',
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _addExtra,
                  icon: const Icon(Icons.add),
                  label: const Text('Thêm phụ thu'),
                ),
              ),
              for (var i = 0; i < _extras.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_extras[i].description),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(formatInvoiceMoney(_extras[i].amount)),
                      IconButton(
                        onPressed: () => setState(() => _extras.removeAt(i)),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Tổng ước tính',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        formatInvoiceMoney(estimated),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _submitting || !data.canCreate
                    ? null
                    : () => _submit(data),
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Tạo hóa đơn'),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  List<InvoiceFeeItem> _currentFees() {
    return (_feeItems.isEmpty ? const <InvoiceFeeItem>[] : _feeItems)
        .map(_withInputs)
        .toList();
  }

  InvoiceFeeItem _withInputs(InvoiceFeeItem fee) {
    final method = fee.calculationMethod.toLowerCase();
    if (method == 'meter') {
      return fee.copyWith(
        previousReading: int.tryParse(
          _prevControllers[fee.feeTypeId]?.text.trim() ?? '',
        ),
        currentReading: int.tryParse(
          _currControllers[fee.feeTypeId]?.text.trim() ?? '',
        ),
      );
    }
    if (method == 'per_person') {
      return fee.copyWith(
        quantity: int.tryParse(
          _qtyControllers[fee.feeTypeId]?.text.trim() ?? '',
        ),
      );
    }
    return fee;
  }

  double _estimateFee(InvoiceFeeItem fee) => _withInputs(fee).estimatedAmount;

  void _addExtra() {
    final amount = double.tryParse(_extraAmountController.text.trim());
    final description = _extraDescController.text.trim();
    if (description.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nhập mô tả và số tiền phụ thu hợp lệ.')),
      );
      return;
    }
    setState(() {
      _extras.add(
        ExtraCharge(
          itemType: 'other',
          description: description,
          amount: amount,
        ),
      );
      _extraDescController.clear();
      _extraAmountController.clear();
    });
  }

  Future<void> _submit(CreateInvoiceOptions options) async {
    if (_dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn hạn thanh toán.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await ref
          .read(invoiceRepositoryProvider)
          .createInvoice(
            CreateInvoiceRequest(
              contractId: options.contractId,
              roomId: options.roomId,
              periodMonth: options.periodMonth,
              dueDate: toInvoiceApiDate(_dueDate!),
              feeItems: _currentFees(),
              extraCharges: _extras,
            ),
          );
      ref.invalidate(invoicesProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.invoiceId == null
                ? result.message
                : 'Tạo hóa đơn #${result.invoiceId} thành công.',
          ),
        ),
      );
      if (result.invoiceId != null) {
        context.go('/app/invoices/${result.invoiceId}');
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
