import 'package:flutter/material.dart';

import '../../../shared/widgets/app_empty_state.dart';

class TenantsScreen extends StatelessWidget {
  const TenantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quan ly khach thue')),
      body: const AppEmptyState(
        title: 'Chua cau hinh API khach thue',
        message:
            'Backend hien co chua co controller CRUD khach thue rieng. Module nay da san sang de gan endpoint khi co API.',
        icon: Icons.people_outline,
      ),
    );
  }
}
