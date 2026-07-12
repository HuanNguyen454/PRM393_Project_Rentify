import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_empty_state.dart';

class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Theo dõi thanh toán')),
      body: const AppEmptyState(
        title: 'Theo dõi qua hóa đơn',
        message:
            'Backend hiện có chưa có payment controller riêng. Trang này sẽ nối API thanh toán thật khi nhóm cung cấp endpoint.',
        icon: Icons.payments_outlined,
      ),
    );
  }
}
