import 'package:flutter/material.dart';

import '../../../shared/widgets/app_empty_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thong bao trong ung dung')),
      body: const AppEmptyState(
        title: 'Chua cau hinh API thong bao',
        message:
            'Module notification chi tao route, UI shell va repository interface. Khong tao backend gia.',
        icon: Icons.notifications_outlined,
      ),
    );
  }
}
