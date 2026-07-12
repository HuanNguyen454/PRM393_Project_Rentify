import 'package:flutter/material.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng ký')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Màn hình đăng ký OTP đã có repository kết nối api/auth/register. Team sẽ bổ sung form chi tiết tại đây.',
        ),
      ),
    );
  }
}
