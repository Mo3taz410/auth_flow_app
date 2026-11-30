import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';

class VerifyPhoneOtpForm extends StatelessWidget {
  final String phoneNumber;
  final TextEditingController otpController;
  final VoidCallback onVerifyOtpPressed;
  final VoidCallback onChangePhonePressed;

  const VerifyPhoneOtpForm({
    super.key,
    required this.phoneNumber,
    required this.otpController,
    required this.onVerifyOtpPressed,
    required this.onChangePhonePressed,
  });

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueAccent),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        const Text(
          'Verify OTP Code',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter the 6-digit OTP code sent to $phoneNumber.',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 32),
        Center(
          child: Pinput(
            length: 6,
            controller: otpController,
            defaultPinTheme: defaultPinTheme,
            focusedPinTheme: defaultPinTheme.copyWith(
              decoration: defaultPinTheme.decoration?.copyWith(
                border: Border.all(color: Colors.blue, width: 2),
              ),
            ),
            onCompleted: (_) => onVerifyOtpPressed(),
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: onVerifyOtpPressed,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text('Verify Code'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: onChangePhonePressed,
          child: const Text('Change Phone Number'),
        ),
      ],
    );
  }
}
