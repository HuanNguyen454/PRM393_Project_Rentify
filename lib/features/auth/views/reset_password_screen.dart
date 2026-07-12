import 'package:flutter/material.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Khôi phục mật khẩu')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Repository đã kết nối forgot-password và reset-password. Team sẽ bổ sung form OTP tại đây.',
        ),
      ),
    );
  }
}
