import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

/// Authentication boundary. Mock mode is explicit and labelled in the UI;
/// real mode requires a configured Supabase project (SMS provider for phone
/// OTP, Google provider for OAuth) — see docs/backend-setup.md.
abstract interface class AuthService {
  bool get isMock;
  Future<void> requestPhoneOtp(String phoneE164);
  Future<void> verifyPhoneOtp(String phoneE164, String code);
  Future<void> signInWithGoogle();
  Future<void> signOut();
}

class MockAuthService implements AuthService {
  const MockAuthService();

  /// Demo OTP shown in the UI in mock mode only.
  static const demoCode = '123456';

  @override
  bool get isMock => true;

  @override
  Future<void> requestPhoneOtp(String phoneE164) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  @override
  Future<void> verifyPhoneOtp(String phoneE164, String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (code != demoCode) {
      throw const AuthServiceException(
        'That code is not correct. In demo mode use $demoCode.',
      );
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    throw const AuthServiceException(
      'Google sign-in needs a configured Supabase project. '
      'See docs/backend-setup.md, or continue in demo mode.',
    );
  }

  @override
  Future<void> signOut() async {}
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);
  final SupabaseClient _client;

  @override
  bool get isMock => false;

  @override
  Future<void> requestPhoneOtp(String phoneE164) async {
    try {
      await _client.auth.signInWithOtp(phone: phoneE164);
    } on AuthException catch (e) {
      throw AuthServiceException(e.message);
    }
  }

  @override
  Future<void> verifyPhoneOtp(String phoneE164, String code) async {
    try {
      await _client.auth.verifyOTP(
        phone: phoneE164,
        token: code,
        type: OtpType.sms,
      );
    } on AuthException catch (e) {
      throw AuthServiceException(e.message);
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        // Web returns to the current origin; mobile uses the deep link
        // registered in AndroidManifest / Info.plist and Supabase settings.
        redirectTo: kIsWeb ? null : AppConfig.authRedirectUrl,
      );
    } on AuthException catch (e) {
      throw AuthServiceException(e.message);
    }
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);
  final String message;
  @override
  String toString() => message;
}

AuthService createAuthService() => AppConfig.hasSupabase
    ? SupabaseAuthService(Supabase.instance.client)
    : const MockAuthService();
