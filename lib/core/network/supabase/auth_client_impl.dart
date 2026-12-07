import 'package:auth_flow_app/core/network/supabase/auth_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthClientImpl implements AuthClient {
  final GoTrueClient goTrueClient;
  final FunctionsClient functionsClient;
  AuthClientImpl(this.goTrueClient, this.functionsClient);

  @override
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    return await goTrueClient.signUp(email: email, password: password, data: {'display_name': displayName});
  }

  @override
  Future<AuthResponse> signInWithEmail({required String email, required String password}) async {
    return await goTrueClient.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> resetPassword({required String email}) async {
    await goTrueClient.resetPasswordForEmail(email);
  }

  @override
  Future<AuthResponse> verifyOtp({required String otp, required String email}) async {
    return await goTrueClient.verifyOTP(token: otp, type: OtpType.recovery, email: email);
  }

  @override
  Future<UserResponse> updatePassword({required String password}) async {
    return await goTrueClient.updateUser(UserAttributes(password: password));
  }

  @override
  Future<AuthResponse> signInWithIdToken({required String idToken, required OAuthProvider provider}) async {
    return await goTrueClient.signInWithIdToken(idToken: idToken, provider: provider);
  }

  @override
  Future<bool> signInWithOAuth({required String callbackUrl, required OAuthProvider provider}) async {
    return await goTrueClient.signInWithOAuth(redirectTo: callbackUrl, provider);
  }

  @override
  Future<void> signInWithPhoneNumber({required String phoneNumber}) async {
    await goTrueClient.signInWithOtp(phone: phoneNumber);
  }

  @override
  Future<AuthResponse> verifyPhoneNumber({required String phoneNumber, required String otpCode}) async {
    return await goTrueClient.verifyOTP(phone: phoneNumber, token: otpCode, type: OtpType.sms);
  }

  @override
  User? get currentUser => goTrueClient.currentUser;

  @override
  Future<void> signOut() async {
    return await goTrueClient.signOut(scope: SignOutScope.global);
  }

  @override
  Stream<AuthState> get onAuthStateChange => goTrueClient.onAuthStateChange;

  @override
  Future<UserResponse> updateUser(UserAttributes attributes) async {
    return await goTrueClient.updateUser(attributes);
  }

  @override
  Future<void> sendMagicLink({required String email}) {
    // TODO: implement sendMagicLink
    throw UnimplementedError();
  }

  @override
  Future<void> deleteAccount() async {
    final response = await functionsClient.invoke('bright-responder');
    await goTrueClient.signOut(scope: SignOutScope.global);
    if (response.status != 200) {
      throw const AuthException('Failed to delete account');
    }
  }
}
