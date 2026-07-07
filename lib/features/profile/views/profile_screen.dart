import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/view_models/auth_view_model.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authViewModelProvider);
    final session = authState.hasValue ? authState.value : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Ho so ca nhan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: Text(
                session?.fullName.isNotEmpty == true
                    ? session!.fullName
                    : 'Nguoi dung Rentify',
              ),
              subtitle: Text(
                session?.email ??
                    'Thong tin profile se doc tu API khi co endpoint.',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Cap nhat ho so'),
              subtitle: const Text('Dang cho API profile tu backend.'),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              await ref.read(authViewModelProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout),
            label: const Text('Dang xuat'),
          ),
        ],
      ),
    );
  }
}
