import 'package:flutter/material.dart';

import '../../../shared/widgets/app_empty_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thông báo trong ứng dụng')),
      body: const AppEmptyState(
        title: 'Chưa cấu hình API thông báo',
        message:
            'Module notification chỉ tạo route, UI shell và repository interface. Không tạo backend giả.',
        icon: Icons.notifications_outlined,
      ),
    );
  }
}
