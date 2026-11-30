import 'package:auth_flow_app/core/di/injection_container.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/phone_auth/phone_auth_bloc.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/phone_auth/phone_auth_event.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/phone_auth/phone_auth_state.dart';
import 'package:auth_flow_app/features/auth/presentation/components/send_phone_otp_form.dart';
import 'package:auth_flow_app/features/auth/presentation/components/verify_phone_otp_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PhoneAuthPage extends StatelessWidget {
  const PhoneAuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<PhoneAuthBloc>(),
      child: const PhoneAuthView(),
    );
  }
}

class PhoneAuthView extends StatefulWidget {
  const PhoneAuthView({super.key});

  @override
  State<PhoneAuthView> createState() => _PhoneAuthViewState();
}

class _PhoneAuthViewState extends State<PhoneAuthView> {
  bool _isOtpSent = false;

  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _onSendOtpPressed() {
    if (_formKey.currentState!.validate()) {
      context.read<PhoneAuthBloc>().add(
            SendOTPEvent(phoneNumber: _phoneController.text.trim()),
          );
    }
  }

  void _onVerifyOtpPressed() {
    if (_otpController.text.trim().isNotEmpty) {
      context.read<PhoneAuthBloc>().add(
            VerifyOTPEvent(
              phoneNumber: _phoneController.text.trim(),
              otpCode: _otpController.text.trim(),
            ),
          );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the OTP code'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isOtpSent ? 'Verify OTP' : 'Phone Login'),
      ),
      body: BlocListener<PhoneAuthBloc, PhoneAuthState>(
        listener: (context, state) {
          if (state is PhoneAuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is OTPSent) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('OTP sent to ${state.phoneNumber}'),
              ),
            );
            setState(() {
              _isOtpSent = true;
            });
          } else if (state is PhoneAuthSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Phone authentication successful!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pushReplacementNamed('/home');
          }
        },
        child: BlocBuilder<PhoneAuthBloc, PhoneAuthState>(
          builder: (context, state) {
            if (state is PhoneAuthLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: _isOtpSent
                  ? VerifyPhoneOtpForm(
                      phoneNumber: _phoneController.text,
                      otpController: _otpController,
                      onVerifyOtpPressed: _onVerifyOtpPressed,
                      onChangePhonePressed: () {
                        setState(() {
                          _isOtpSent = false;
                        });
                      },
                    )
                  : SendPhoneOtpForm(
                      formKey: _formKey,
                      phoneController: _phoneController,
                      onSendOtpPressed: _onSendOtpPressed,
                    ),
            );
          },
        ),
      ),
    );
  }
}
