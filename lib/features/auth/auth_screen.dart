import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/aurora.dart';
import '../../core/widgets/common.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

final authServiceProvider = Provider<AuthService>((ref) => createAuthService());

/// Phone OTP + Google sign-in. In mock mode the demo OTP is shown openly;
/// real mode talks to Supabase Auth (SMS provider / Google OAuth must be
/// configured — see docs/backend-setup.md).
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _phoneController = TextEditingController();
  final _otpControllers = List.generate(6, (_) => TextEditingController());
  final _otpFocus = List.generate(6, (_) => FocusNode());
  String _countryCode = '+91';

  @override
  void initState() {
    super.initState();
    // Audit P1-12: focusing a filled OTP box selects its digit, so
    // typing replaces it instead of doing nothing.
    for (var i = 0; i < _otpFocus.length; i++) {
      final index = i;
      _otpFocus[index].addListener(() {
        if (_otpFocus[index].hasFocus &&
            _otpControllers[index].text.isNotEmpty) {
          _otpControllers[index].selection = TextSelection(
            baseOffset: 0,
            extentOffset: _otpControllers[index].text.length,
          );
        }
      });
    }
  }

  bool _otpSent = false;
  bool _busy = false;
  String? _error;
  int _resendIn = 0;
  Timer? _timer;

  @override
  void dispose() {
    _phoneController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocus) {
      f.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  String get _phoneE164 => '$_countryCode${_phoneController.text.trim()}';

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _resendIn = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _resendIn--);
      if (_resendIn <= 0) timer.cancel();
    });
  }

  Future<void> _requestOtp() async {
    final phone = _phoneController.text.trim();
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone) && _countryCode == '+91') {
      setState(() => _error = 'Enter a valid 10-digit mobile number.');
      return;
    }
    if (phone.length < 7) {
      setState(() => _error = 'Enter a valid mobile number.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).requestPhoneOtp(_phoneE164);
      if (!mounted) return;
      // Audit P0-22: a resend must not keep the old digits.
      for (final c in _otpControllers) {
        c.clear();
      }
      setState(() => _otpSent = true);
      _startResendTimer();
      _otpFocus.first.requestFocus();
    } on AuthServiceException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Could not send the code. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyOtp() async {
    final code = _otpControllers.map((c) => c.text).join();
    if (code.length != 6) {
      setState(() => _error = 'Enter the 6-digit code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).verifyPhoneOtp(_phoneE164, code);
      if (!mounted) return;
      ref
          .read(shopProvider.notifier)
          .signIn(ShopUser(name: 'SHOP13 Customer', phone: _phoneE164));
      showShopToast(context, 'Welcome to SHOP13');
      context.go('/home');
    } on AuthServiceException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Verification failed. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).signInWithGoogle();
      // Real mode: the browser/deep-link flow completes sign-in and the
      // auth state listener routes home. Nothing to do here.
    } on AuthServiceException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onOtpChanged(int index, String value) {
    setState(() => _error = null);
    if (value.length > 1) {
      // Pasted/autofilled code: spread digits across the boxes.
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var j = 0; j < 6; j++) {
        _otpControllers[j].text = j < digits.length ? digits[j] : '';
      }
      final next = digits.length.clamp(0, 5);
      _otpFocus[next].requestFocus();
    } else if (value.isNotEmpty && index < 5) {
      _otpFocus[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _otpFocus[index - 1].requestFocus();
    }
    if (_otpControllers.every((c) => c.text.length == 1)) {
      _verifyOtp();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMock = ref.watch(authServiceProvider).isMock;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: AuroraBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  const Center(child: ShopLogo(fontSize: 28)),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    _otpSent ? 'Enter your code' : 'Sign in',
                    style: Theme.of(context).textTheme.headlineLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _otpSent ? 'We sent a 6-digit code to $_phoneE164' : 'Sign in for faster checkout, order tracking and saved favourites.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (!_otpSent) ...[
                    Row(
                      children: [
                        SizedBox(
                          width: 104,
                          child: DropdownButtonFormField<String>(
                            initialValue: _countryCode,
                            decoration: const InputDecoration(
                              labelText: 'Country',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: '+91',
                                child: Text('+91 IN'),
                              ),
                              DropdownMenuItem(
                                value: '+1',
                                child: Text('+1 US'),
                              ),
                              DropdownMenuItem(
                                value: '+44',
                                child: Text('+44 UK'),
                              ),
                              DropdownMenuItem(
                                value: '+971',
                                child: Text('+971 AE'),
                              ),
                            ],
                            onChanged: (value) => setState(() {
                              _countryCode = value ?? '+91';
                              _error = null;
                              if (_countryCode == '+91' &&
                                  _phoneController.text.length > 10) {
                                _phoneController.text = _phoneController.text
                                    .substring(0, 10);
                              }
                            }),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            // Audit P1-12: 10-digit cap is India-only.
                            maxLength: _countryCode == '+91' ? 10 : 15,
                            onChanged: (_) {
                              if (_error != null) {
                                setState(() => _error = null);
                              }
                            },
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Mobile number',
                              hintText: '98765 43210',
                              counterText: '',
                            ),
                            onSubmitted: (_) => _requestOtp(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: _busy ? null : _requestOtp,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        minimumSize: const Size.fromHeight(
                          AppSpacing.buttonHeight,
                        ),
                      ),
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.white,
                              ),
                            )
                          : const Text('Send OTP'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'or',
                            style: TextStyle(color: AppColors.warmGrey),
                          ),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _google,
                      icon: const Text(
                        'G',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      label: const Text('Continue with Google'),
                    ),
                  ] else ...[
                    // Audit P1-12: flexible boxes (no overflow under
                    // 360dp), paste-a-code distributes the digits,
                    // oneTimeCode autofill, per-box semantics.
                    AutofillGroup(
                      child: Row(
                        children: [
                          for (var i = 0; i < 6; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: Semantics(
                                label: 'Code digit ${i + 1} of 6',
                                child: TextField(
                                  controller: _otpControllers[i],
                                  focusNode: _otpFocus[i],
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  textInputAction: i < 5
                                      ? TextInputAction.next
                                      : TextInputAction.done,
                                  autofillHints: i == 0
                                      ? const [AutofillHints.oneTimeCode]
                                      : null,
                                  maxLength: 6,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration: InputDecoration(
                                    counterText: '',
                                    filled: true,
                                    fillColor: _otpControllers[i].text.isEmpty
                                        ? AppColors.white
                                        : AppColors.peach,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  onChanged: (value) => _onOtpChanged(i, value),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: _busy ? null : _verifyOtp,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        minimumSize: const Size.fromHeight(
                          AppSpacing.buttonHeight,
                        ),
                      ),
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.white,
                              ),
                            )
                          : const Text('Verify and continue'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => setState(() {
                            _otpSent = false;
                            _error = null;
                            for (final c in _otpControllers) {
                              c.clear();
                            }
                          }),
                          child: const Text('Change number'),
                        ),
                        TextButton(
                          onPressed: _resendIn > 0 || _busy
                              ? null
                              : _requestOtp,
                          child: Text(
                            _resendIn > 0
                                ? 'Resend in ${_resendIn}s'
                                : 'Resend OTP',
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBE9E7),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Semantics(
                        liveRegion: true,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(_error!)),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (isMock) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.peach,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Text(
                        'Demo mode: no SMS is sent. Use OTP ${MockAuthService.demoCode} '
                        'to sign in. Connect Supabase to enable real phone OTP and Google sign-in.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  TextButton(
                    onPressed: () => context.go('/home'),
                    child: const Text('Continue as guest'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'By continuing, you agree to our Terms and Privacy Policy.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.warmGrey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
