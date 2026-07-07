import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_empty_state.dart';

class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Theo doi thanh toan')),
      body: const AppEmptyState(
        title: 'Theo doi qua hoa don',
        message:
            'Backend hien co chua co payment controller rieng. Trang nay se noi API thanh toan that khi nhom cung cap endpoint.',
        icon: Icons.payments_outlined,
      ),
    );
  }
}
