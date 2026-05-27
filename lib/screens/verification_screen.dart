import 'package:flutter/material.dart';
import 'dart:async';
import '../widgets/otp_input_field.dart';
import '../widgets/custom_button.dart';
import 'verification_success_screen.dart';

class VerificationScreen extends StatefulWidget {
  final String email;

  const VerificationScreen({super.key, required this.email});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  bool _hasError = false;
  int _resendTimer = 30;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    setState(() {
      _canResend = false;
      _resendTimer = 30;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer == 0) {
        timer.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _resendTimer--);
      }
    });
  }

  String get _otpCode => _controllers.map((c) => c.text).join();

  void _clearError() {
    if (_hasError) setState(() => _hasError = false);
  }

  Future<void> _verifyOtp() async {
    if (_otpCode.length != 6) return;

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 2));

    const mockCorrectCode = '123456';

    if (_otpCode == mockCorrectCode) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const VerificationSuccessScreen()),
        );
      }
    } else {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
      for (var c in _controllers) c.clear();
      _focusNodes[0].requestFocus();
    }
  }

  void _resendCode() {
    if (!_canResend) return;
    _startResendTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New code sent!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 60),
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFA726),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.email_outlined,
                    color: Colors.white, size: 36),
              ),
              const SizedBox(height: 24),
              const Text(
                'Verify Your Account',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 12),
              Text(
                _hasError
                    ? 'Please check the code sent to your email ${widget.email} and try again.'
                    : 'Please enter the code sent to your email\n${widget.email} for verification.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: _hasError ? Colors.red : Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return OtpInputField(
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    hasError: _hasError,
                    onChanged: _clearError,
                  );
                }),
              ),
              const SizedBox(height: 40),
              CustomButton(
                text: 'Verify',
                onPressed: _isLoading ? () {} : _verifyOtp,
                backgroundColor: const Color(0xFF0F9D58),
                textColor: Colors.white,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive any code? ",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: _canResend ? _resendCode : null,
                    child: Text(
                      _canResend
                          ? 'Resend Code'
                          : 'Code resends in 00:${_resendTimer.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        color: _canResend
                            ? const Color(0xFFFFA000)
                            : Colors.grey.shade400,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
