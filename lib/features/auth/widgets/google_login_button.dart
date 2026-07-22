import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exception.dart';
import '../models/auth_requests.dart';
import '../providers/auth_provider.dart';
import 'google_web_button.dart' as web_button;

class GoogleLoginButton extends ConsumerStatefulWidget {
  const GoogleLoginButton({super.key});

  @override
  ConsumerState<GoogleLoginButton> createState() => _GoogleLoginButtonState();
}

class _GoogleLoginButtonState extends ConsumerState<GoogleLoginButton> {
  static Future<void>? _initializeFuture;
  static String? _initializedClientId;

  StreamSubscription<GoogleSignInAuthenticationEvent>? _webAuthSubscription;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_initializeWebGoogleSignIn());
      });
    }
  }

  @override
  void dispose() {
    unawaited(_webAuthSubscription?.cancel());
    super.dispose();
  }

  Future<void> _loginWithGoogle() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final config = ref.read(appConfigProvider);
      final serverClientId = config.googleServerClientId.trim();

      if (serverClientId.isEmpty) {
        throw const AppException(
          'Chưa cấu hình GoogleServerClientId cho Google login.',
        );
      }

      await _initializeGoogleSignIn(serverClientId);
      debugPrint('GoogleSignIn initialized.');

      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw AppException(_unsupportedPlatformMessage());
      }

      final account = await GoogleSignIn.instance.authenticate();
      debugPrint('GoogleSignIn account selected: ${account.email}.');
      await _loginBackendWithGoogleAccount(account);
    } on GoogleSignInException catch (error) {
      debugPrint(
        'GoogleSignInException: ${error.code.name} - ${error.description}',
      );
      if (!mounted) return;
      _showError(_googleErrorMessage(error));
    } on AppException catch (error) {
      debugPrint('Google login AppException: ${error.message}');
      if (!mounted) return;
      _showError(error.message);
    } catch (error) {
      debugPrint('Google login unexpected error: $error');
      if (!mounted) return;
      _showError('Không thể đăng nhập bằng Google. Vui lòng thử lại.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _initializeWebGoogleSignIn() async {
    try {
      final config = ref.read(appConfigProvider);
      final serverClientId = config.googleServerClientId.trim();

      if (serverClientId.isEmpty) {
        throw const AppException(
          'Chưa cấu hình GoogleServerClientId cho Google login.',
        );
      }

      await _initializeGoogleSignIn(serverClientId);
      _webAuthSubscription ??= GoogleSignIn.instance.authenticationEvents.listen(
        _handleWebAuthenticationEvent,
        onError: _handleWebAuthenticationError,
      );
    } on AppException catch (error) {
      if (mounted) _showError(error.message);
    } catch (error) {
      debugPrint('Google web initialization error: $error');
      if (mounted) {
        _showError('Không thể khởi tạo Google login trên Web.');
      }
    }
  }

  Future<void> _handleWebAuthenticationEvent(
    GoogleSignInAuthenticationEvent event,
  ) async {
    final account = switch (event) {
      GoogleSignInAuthenticationEventSignIn() => event.user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };

    if (account == null || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _loginBackendWithGoogleAccount(account);
    } on GoogleSignInException catch (error) {
      debugPrint(
        'GoogleSignInException: ${error.code.name} - ${error.description}',
      );
      if (_isCanceled(error)) return;
      if (mounted) _showError(_googleErrorMessage(error));
    } on AppException catch (error) {
      debugPrint('Google web login AppException: ${error.message}');
      if (mounted) _showError(error.message);
    } catch (error) {
      debugPrint('Google web login unexpected error: $error');
      if (mounted) {
        _showError('Không thể đăng nhập bằng Google. Vui lòng thử lại.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleWebAuthenticationError(Object error) {
    debugPrint('Google web authentication error: $error');
    if (!mounted) return;
    if (error is GoogleSignInException) {
      if (_isCanceled(error)) return;
      _showError(_googleErrorMessage(error));
      return;
    }
    _showError('Không thể đăng nhập bằng Google trên Web.');
  }

  Future<void> _loginBackendWithGoogleAccount(
    GoogleSignInAccount account,
  ) async {
    final authorization = await account.authorizationClient.authorizeScopes(
      const ['email', 'profile'],
    );
    final accessToken = authorization.accessToken;

    if (accessToken.isEmpty) {
      throw const AppException('Google không trả về access token.');
    }

    final success = await ref
        .read(authProvider.notifier)
        .googleLogin(GoogleLoginRequest(accessToken: accessToken));
    debugPrint('Backend Google login success: $success.');

    if (!mounted) return;

    if (success) {
      context.go('/app/dashboard');
      return;
    }

    final error = ref.read(authProvider).error;
    debugPrint('Backend Google login error: $error.');
    throw AppException(_extractErrorMessage(error));
  }

  Future<void> _initializeGoogleSignIn(String serverClientId) async {
    if (_initializeFuture != null && _initializedClientId == serverClientId) {
      return _initializeFuture;
    }

    _initializedClientId = serverClientId;
    _initializeFuture = kIsWeb
        ? GoogleSignIn.instance.initialize(clientId: serverClientId)
        : GoogleSignIn.instance.initialize(serverClientId: serverClientId);

    try {
      await _initializeFuture;
    } catch (_) {
      _initializeFuture = null;
      _initializedClientId = null;
      rethrow;
    }
  }

  String _extractErrorMessage(Object? error) {
    if (error is AppException) return error.message;
    return 'Không thể đăng nhập bằng Google. Vui lòng thử lại.';
  }

  String _unsupportedPlatformMessage() {
    final platform = kIsWeb ? 'Web' : defaultTargetPlatform.name;
    return 'Google login trực tiếp chưa hỗ trợ trên $platform. '
        'Hãy chạy app trên Android/iOS/macOS, hoặc dùng nút Google Sign-In SDK riêng cho Web.';
  }

  String _googleErrorMessage(GoogleSignInException error) {
    if (error.code == GoogleSignInExceptionCode.canceled) {
      return 'Google login bị hủy. Chi tiết: ${error.description ?? error.code.name}.';
    }

    return 'Không thể đăng nhập bằng Google (${error.code.name}). ${error.description ?? 'Vui lòng kiểm tra cấu hình OAuth.'}';
  }

  bool _isCanceled(GoogleSignInException error) {
    return error.code == GoogleSignInExceptionCode.canceled;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDisabled = _isLoading || authState.isLoading;

    if (kIsWeb) {
      return Center(child: web_button.renderGoogleWebButton());
    }

    return OutlinedButton.icon(
      onPressed: isDisabled ? null : _loginWithGoogle,
      icon: _isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.g_mobiledata, size: 28),
      label: Text(_isLoading ? 'Đang đăng nhập...' : 'Tiếp tục với Google'),
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    );
  }
}
